import 'dart:convert';
import 'dart:ui'; // Required for ImageFilter

import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:whizz_ev/controllers/settlementController.dart';
import 'package:whizz_ev/screens/PaymentHistory1.dart';
import 'package:whizz_ev/screens/advancePayment.dart';
import 'package:whizz_ev/screens/homepage.dart';
import 'package:http/http.dart' as http;

class SettlementsScreen extends StatefulWidget {
  const SettlementsScreen({
    super.key,
  });

  @override
  State<SettlementsScreen> createState() => _SettlementsScreenState();
}

class _SettlementsScreenState extends State<SettlementsScreen> {
  static final MethodChannel _channel = MethodChannel('easebuzz');
  Rx<List<bool>> paidList = Rx<List<bool>>([]);
  final controller = Get.put(SettlementController());

  // Updated Modern Icons
  List<IconData> iconList = [
    Icons.dashboard_rounded,
    Icons.account_balance_wallet_rounded,
  ];
  List<String> iconname = ["Home", "Settlements"];
  int _bottomNavIndex = 1;
  bool isLoading1 = false;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> callLambdaAPI() async {
    final String apiUrl =
        'https://go1jsg70g3.execute-api.ap-south-1.amazonaws.com/default/IOT-Resume-Stop-API';

    final Map<String, dynamic> requestBody = {
      "device_imei": controller.deviceImei.toString(),
      "companyCode": "Roadcast",
      "username": controller.username.toString(),
      "password": controller.password.toString(),
      "type": "engineResume"
    };

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        if (response.body == "null") {
          print('API Response is null');
          showdialog("PAYMENT SUCCESSFUL",
              "Failed to start Vehicle, Contact your WhizzEV Team Lead");
        } else {
          final jsonResponse = json.decode(response.body);
          print('API Response: $jsonResponse');

          if (jsonResponse != null &&
              jsonResponse is Map &&
              jsonResponse.containsKey('error') &&
              jsonResponse['error'] == 'Second API request failed') {
            print(
                'API Response contains error message: Second API request failed');
            showdialog("PAYMENT SUCCESSFUL",
                "Failed to start Vehicle, Contact your WhizzEV Team Lead");
          } else if (jsonResponse != null &&
              jsonResponse is Map &&
              jsonResponse.containsKey('error') &&
              jsonResponse['error'] == 'API request failed') {
            showdialog("PAYMENT SUCCESSFUL",
                "Failed to start Vehicle, Contact your WhizzEV Team Lead");
          } else {
            callLambdaAPI2(jsonResponse['task_id']);
          }
        }
        print('API Response: ${response.body}');
      } else {
        print('API Request failed with status code ${response.statusCode}');
        print('Response Body: ${response.body}');
        showdialog("PAYMENT SUCCESSFUL",
            "Failed to start Vehicle, Contact your WhizzEV Team Lead");
      }
    } catch (e) {
      print('API Request Error: $e');
    }
  }

  Future<void> callLambdaAPI2(String taskId) async {
    final String apiUrl =
        'https://7olbxlv5f1.execute-api.ap-south-1.amazonaws.com/default/Check-task-status-API';

    final Map<String, dynamic> requestBody = {
      "companyCode": "Roadcast",
      "task_id": taskId,
    };

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        if (jsonResponse['state'] != 'SUCCESS') {
          print('API Response is null');
          showdialog("PAYMENT SUCCESSFUL",
              "Failed to start Vehicle, Contact your WhizzEV Team Lead");
        } else {
          final jsonResponse = json.decode(response.body);
          print('API Response: $jsonResponse');

          if (jsonResponse['data']['status'] == 'failed') {
            print(
                'API Response contains error message: Second API request failed');
            showdialog("PAYMENT SUCCESSFUL",
                "Failed to start Vehicle, Contact your WhizzEV Team Lead");
          } else {
            showdialog("PAYMENT SUCCESSFUL", "Vechile Start Sucessfully");
            controller.updateVehicleIOT();
          }
        }
        print('API Response: ${response.body}');
      } else {
        print('API Request failed with status code ${response.statusCode}');
        print('Response Body: ${response.body}');
        showdialog("PAYMENT SUCCESSFUL",
            "Failed to start Vehicle, Contact your WhizzEV Team Lead");
      }
    } catch (e) {
      print('API Request Error: $e');
    }
  }

  Future<String> fetchData() async {
    setState(() {
      isLoading1 = true;
    });
    await controller.fetchRentPrice();
    await controller.fetchSettlementLast7Days();
    setState(() {
      isLoading1 = false;
    });
    return "Data fetched successfully";
  }

  @override
  Widget build(BuildContext context) {
    return _bottomNavIndex == 1
        ? Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      resizeToAvoidBottomInset: false,
      backgroundColor: Color(0xFFF2F6FF), // New Background
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.transparent,
        leading: GestureDetector(
            onTap: () {
              setState(() {
                _bottomNavIndex = 0;
              });
              Get.to(() => HomePage());
            },
            child: Container(
              margin: EdgeInsets.only(left: 10),
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)]
              ),
              child: Icon(Icons.arrow_back_ios_new, color: Color(0xFF172739), size: 20),
            )),
        title: Text(
          "Settlements".tr,
          style: TextStyle(color: Color(0xFF172739), fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),

      body: isLoading1
          ? Center(child: CircularProgressIndicator())
          : Stack(
        children: [
          // --- AMBIENT BACKGROUND MESH ---
          Positioned(
            top: -100,
            left: -100,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
              child: Container(
                height: 300,
                width: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF4B72FC).withOpacity(0.2),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 100,
            right: -50,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
              child: Container(
                height: 200,
                width: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.purple.withOpacity(0.15),
                ),
              ),
            ),
          ),

          // --- MAIN CONTENT ---
          Container(
            margin: EdgeInsets.only(top: 100, left: 16, right: 16),
            child: Column(
              children: [
                // 1. HERO BALANCE CARD
                Container(
                  padding: EdgeInsets.all(25),
                  decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF4B72FC), Color(0xFF2E5BFF)],
                      ),
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0xFF4B72FC).withOpacity(0.4),
                          blurRadius: 15,
                          offset: Offset(0, 10),
                        )
                      ]
                  ),
                  height: 220,
                  width: MediaQuery.of(context).size.width,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                          Text(
                            "Due Balance".tr,
                            style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 16, fontWeight: FontWeight.w500),
                          ),
                          SizedBox(height: 5),
                          Obx(() => Text(
                            (controller.advanceAmount1.value?.toInt() ?? 0) < 0
                                ? "Rs. ${(-1 * (controller.advanceAmount1.value?.toInt() ?? 0)).toString()}"
                                : "Rs. 0",
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 36,
                                fontWeight: FontWeight.bold),
                          )),
                        ],
                      ),

                      // PAY NOW BUTTON
                      GestureDetector(
                        onTap: () async {
                          if ((controller.advanceAmount1.value?.toInt() ?? 0) >= 0) {
                            Get.snackbar(
                                "Attention", "invalid amount");
                          } else {
                            int totalRentDue = -1 *
                                controller.advanceAmount1.value!
                                    .toInt();
                            String txnid = const Uuid().v1();
                            var bytes = utf8.encode(
                                "VQPGSS2XLD|${txnid.toString()}|${totalRentDue.toString()}|RiderRent|${controller.firstname.toString()}|${controller.email.toString()}|||||||||||EM3GOB5QJD");
                            var hash = sha512.convert(bytes);

                            var requestBody = {
                              'key': 'VQPGSS2XLD',
                              'txnid': txnid,
                              'amount': totalRentDue.toString(),
                              'productinfo': 'RiderRent',
                              'firstname':
                              controller.firstname.toString(),
                              'phone':
                              controller.mobile.toString(),
                              'email':
                              controller.email.toString(),
                              'surl':
                              'http://localhost:3000/response',
                              'furl':
                              'http://localhost:3000/response',
                              'hash': hash.toString(),
                            };
                            var body =
                                Uri(queryParameters: requestBody)
                                    .query;
                            var response = await http.post(
                              Uri.parse(
                                  'https://pay.easebuzz.in/payment/initiateLink'),
                              headers: {
                                'Accept': 'application/json',
                                'Content-Type':
                                'application/x-www-form-urlencoded',
                                'Cookie': 'Path=/',
                              },
                              body: body,
                            );

                            if (response.statusCode == 200) {
                              var responseData =
                              json.decode(response.body);
                              String accessKey =
                              responseData['data'];
                              Object parameters = {
                                "access_key": accessKey,
                                "pay_mode": "production"
                              };
                              final paymentResponse =
                              await _channel.invokeMethod(
                                  "payWithEasebuzz",
                                  parameters);

                              Map<dynamic, dynamic>
                              responseData1 = paymentResponse
                              as Map<dynamic, dynamic>;
                              String head =
                              responseData1['result'];
                              Map<dynamic, dynamic> payment =
                              responseData1[
                              'payment_response'];
                              String mess = payment['error'];
                              String? status = payment['status'];

                              Get.snackbar(head, mess,
                                  backgroundColor:
                                  status == 'success'
                                      ? Colors.blueAccent
                                      : Colors.red);
                              if (status == 'success') {
                                await controller.addSettlement(
                                    txnid,
                                    totalRentDue.toDouble(),
                                    'Payment',
                                    'Credited',
                                    'Success',
                                    payment);
                                await controller.updateAdvance(0);
                                setState(() {
                                  controller.advanceAmount1
                                      .value = 0;
                                });
                                if (controller.vehicleAssign
                                    .value !=
                                    'not assigned' &&
                                    controller.vehicleAssign
                                        .value !=
                                        null) {
                                  if (controller.deviceImei
                                      .value !=
                                      null &&
                                      controller.vehicleIOT
                                          .value ==
                                          false) {
                                    await callLambdaAPI();
                                  }
                                }
                              } else {
                                await controller.addSettlement(
                                    txnid,
                                    0,
                                    'Payment',
                                    'Credited',
                                    head,
                                    payment);
                              }
                            }
                          }
                        },
                        child: Container(
                          decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(15)),
                          height: 55,
                          width: MediaQuery.of(context).size.width * 0.8,
                          child: Center(
                              child: Text(
                                'Pay Now'.tr,
                                style: TextStyle(
                                    color: Color(0xFF4B72FC),
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold),
                              )),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20),

                // 2. SCROLLABLE LIST (Actions + Transactions)
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.only(bottom: 100),
                    children: [
                      // --- ACTION GRID ---
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                Get.to(() => Advancepayment());
                              },
                              child: Container(
                                  height: 140,
                                  decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: Colors.white, width: 2),
                                      boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 15, offset: Offset(0, 5))]
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        padding: EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                            color: Color(0xFFF2F6FF),
                                            shape: BoxShape.circle
                                        ),
                                        child: Icon(Icons.account_balance_wallet, color: Color(0xFF4B72FC), size: 30),
                                      ),
                                      SizedBox(height: 15),
                                      Text("Add Balance".tr, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF172739))),
                                      SizedBox(height: 5),
                                      Text("Tap to pay".tr, style: TextStyle(color: Colors.grey, fontSize: 12)),
                                    ],
                                  )
                              ),
                            ),
                          ),
                          SizedBox(width: 15),
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                Get.to(() => PaymentHistory1());
                              },
                              child: Container(
                                  height: 140,
                                  decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: Colors.white, width: 2),
                                      boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 15, offset: Offset(0, 5))]
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        padding: EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                            color: Color(0xFFF2F6FF),
                                            shape: BoxShape.circle
                                        ),
                                        child: Icon(Icons.history, color: Color(0xFF4B72FC), size: 30),
                                      ),
                                      SizedBox(height: 15),
                                      Text("History".tr, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF172739))),
                                      SizedBox(height: 5),
                                      Text("Check records".tr, style: TextStyle(color: Colors.grey, fontSize: 12)),
                                    ],
                                  )
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 30),

                      // --- BALANCE ROW ---
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Transactions".tr, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF172739))),
                            Obx(() => Text(
                              (controller.advanceAmount1.value?.toInt() ?? 0) > 0
                                  ? "Bal: Rs. ${controller.advanceAmount1.value.toString()}"
                                  : "Bal: Rs. 0",
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xff8CD253)),
                            )),
                          ],
                        ),
                      ),

                      // *** FIX: REMOVED SIZEDBOX COMPLETELY ***

                      // --- TRANSACTION LIST ---
                      Obx(() {
                        return ListView.builder(
                          itemCount: controller.collectionData.length,
                          shrinkWrap: true,
                          physics: ClampingScrollPhysics(),
                          padding: EdgeInsets.zero, // *** FIX: Force Zero Padding ***
                          itemBuilder: (context, index) {
                            var collection = controller.collectionData[index].data() as Map<String, dynamic>;
                            Timestamp? timestamp = collection['timestamp'] as Timestamp?;
                            DateTime? dateTime = timestamp?.toDate();
                            String formattedDate = dateTime != null ? DateFormat('d MMMM y').format(dateTime) : "No Date";

                            String status = collection['voucherStatus'].toString();
                            Color statusColor;
                            if (status == "success" || status == "authorized" || status == "Success" || status == "success/cash") {
                              statusColor = Color(0xff8CD253);
                            } else if (status == "pending") {
                              statusColor = Colors.orangeAccent;
                            } else {
                              statusColor = Colors.redAccent;
                            }

                            return Container(
                              margin: EdgeInsets.only(bottom: 10),
                              padding: EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(color: Colors.white, width: 2),
                                  boxShadow: [
                                    BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 2))
                                  ]
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(formattedDate, style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF172739), fontSize: 14)),
                                      SizedBox(height: 5),
                                      Text(collection['voucherDescription'].toString(),
                                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey[600])),
                                    ],
                                  ),
                                  Text(
                                    'Rs. ${collection['voucherValue'].toString()}',
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: statusColor),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      }),
                      SizedBox(height: 40)
                    ],
                  ),
                )
              ],
            ),
          ),
        ],
      ),

      // --- BOTTOM NAV ---
      bottomNavigationBar: Container(
        decoration: BoxDecoration(color: Colors.transparent),
        height: 105,
        child: AnimatedBottomNavigationBar.builder(
          itemCount: iconList.length,
          tabBuilder: (int index, bool isActive) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  iconList[index],
                  size: 28,
                  color: isActive ? Colors.white : Colors.white.withOpacity(0.6),
                ),
                const SizedBox(height: 4),
                Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      iconname[index].tr,
                      style: TextStyle(
                        fontSize: 12,
                        color: isActive ? Colors.white : Colors.white.withOpacity(0.6),
                      ),
                    ))
              ],
            );
          },
          height: 80,
          activeIndex: _bottomNavIndex,
          gapLocation: GapLocation.center,
          notchMargin: 8,
          elevation: 0,
          gapWidth: 100,
          leftCornerRadius: 32,
          rightCornerRadius: 32,
          notchSmoothness: NotchSmoothness.smoothEdge,
          onTap: (index) {
            setState(() {
              _bottomNavIndex = index;
              if(index == 0) {
                Get.to(() => HomePage());
              }
            });
          },
          backgroundColor: Color(0xFF172739),
        ),
      ),

      // --- FAB ---
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Container(
        height: 70,
        width: 70,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(colors: [Color(0xFF4B72FC), Color(0xFF2E5BFF)]),
          boxShadow: [BoxShadow(color: Color(0xFF4B72FC).withOpacity(0.4), blurRadius: 15, offset: Offset(0, 8))],
        ),
        child: FloatingActionButton(
          backgroundColor: Colors.transparent,
          elevation: 0,
          onPressed: () {
            // Keep empty as per original
          },
          child: Icon(Icons.qr_code_scanner_rounded, size: 30),
        ),
      ),
    )
        : HomePage();
  }

  Future<String> showdialog(String head, String mess) async {
    var result = await Get.dialog<String>(
      WillPopScope(
        onWillPop: () async => false,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Center(
            child: Text("IMPORTANT",
                style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(head,
                  style: TextStyle(color: Colors.blue, fontWeight: FontWeight.w500, fontSize: 15)),
              SizedBox(height: 10),
              Text(mess,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.w400, fontSize: 14)),
            ],
          ),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () {
                    Get.back();
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                        color: Color(0xFF172739), borderRadius: BorderRadius.circular(10)),
                    child: Text("OK", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );

    return result ?? "";
  }
}