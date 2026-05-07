import 'dart:convert';
import 'dart:async';
import 'dart:ui'; // Required for ImageFilter

import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import 'package:whizz_ev/constants.dart';
import 'package:whizz_ev/controllers/settlementController.dart';
import 'package:whizz_ev/screens/homepage.dart';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:whizz_ev/screens/settlement_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Advancepayment extends StatefulWidget {
  const Advancepayment({super.key});

  @override
  State<Advancepayment> createState() => _AdvancepaymentState();
}

class _AdvancepaymentState extends State<Advancepayment> {
  static final MethodChannel _channel = MethodChannel('easebuzz');
  TextEditingController advancecontroller = TextEditingController();

  // Updated icons to match Home Screen style
  List<IconData> iconList = [
    Icons.dashboard_rounded,
    Icons.account_balance_wallet_rounded,
  ];
  List<String> iconname = [
    "Home", "Settlements"
  ];
  int _bottomNavIndex = 0;
  late int no;
  num advanceAmount = 0;
  final controller = Get.put(SettlementController());
  bool isLoading1 = false;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    fetchdata();
  }

  Future<void> fetchdata() async {
    isLoading1 = true;
    // any initial fetch logic you need
    no = 0;
    isLoading1 = false;
    setState(() {});
  }

  /// Find rider document ID by mobile (numeric preferred), mirrors server logic.
  Future<String?> _findRiderIdByMobile(String mobile) async {
    try {
      final String numeric = mobile.replaceAll(RegExp(r'[^0-9]'), '');
      QuerySnapshot<Map<String, dynamic>> snap;

      // First try numeric match
      if (numeric.isNotEmpty) {
        snap = await _firestore.collection('rider').where('mobile', isEqualTo: int.tryParse(numeric) ?? numeric).limit(1).get();
        if (snap.docs.isNotEmpty) return snap.docs.first.id;
      }

      // Fallback to string match
      snap = await _firestore.collection('rider').where('mobile', isEqualTo: mobile).limit(1).get();
      if (snap.docs.isNotEmpty) return snap.docs.first.id;
    } catch (e, st) {
      print('_findRiderIdByMobile error: $e\n$st');
    }
    return null;
  }

  /// Wait for the settlement doc to be marked appliedToAdvance == true.
  Future<bool> _waitForSettlementApplied(String riderId, String txnid, {int timeoutSeconds = 20}) async {
    final Completer<bool> completer = Completer<bool>();
    final docRef = _firestore.collection('rider').doc(riderId).collection('settlements').doc(txnid);

    StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? sub;
    Timer? timer;

    try {
      sub = docRef.snapshots().listen((snap) {
        try {
          if (snap.exists) {
            final data = snap.data();
            if (data != null && data['appliedToAdvance'] == true) {
              if (!completer.isCompleted) completer.complete(true);
            }
          }
        } catch (e) {
          print('_waitForSettlementApplied: listen callback error: $e');
        }
      });

      timer = Timer(Duration(seconds: timeoutSeconds), () {
        if (!completer.isCompleted) completer.complete(false); // timeout
      });

      final result = await completer.future;
      return result;
    } catch (e) {
      print('_waitForSettlementApplied error: $e');
      return false;
    } finally {
      if (sub != null) await sub.cancel();
      if (timer != null && timer.isActive) timer.cancel();
    }
  }

  /// Read authoritative advance value for rider and update controller with it.
  Future<void> _refreshAdvanceFromServer(String riderId) async {
    try {
      final doc = await _firestore.collection('rider').doc(riderId).get();
      if (doc.exists) {
        final data = doc.data();
        final serverAdvance = data?['advance'];
        if (serverAdvance != null) {
          final intAmount = (serverAdvance is num) ? serverAdvance.toInt() : int.tryParse(serverAdvance.toString()) ?? 0;
          await controller.updateAdvance(intAmount);
          print('_refreshAdvanceFromServer: updated controller advance -> $intAmount');
        } else {
          print('_refreshAdvanceFromServer: advance field missing in rider doc');
        }
      } else {
        print('_refreshAdvanceFromServer: rider doc not found: $riderId');
      }
    } catch (e, st) {
      print('_refreshAdvanceFromServer error: $e\n$st');
    }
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
          showDialogMsg("PAYMENT SUCCESSFUL", "Failed to start Vehicle, Contact your WhizzEV Team Lead");
        } else {
          final jsonResponse = json.decode(response.body);
          print('API Response: $jsonResponse');

          if (jsonResponse != null && jsonResponse is Map && jsonResponse.containsKey('error') && (jsonResponse['error'] == 'Second API request failed' || jsonResponse['error'] == 'API request failed')) {
            print('API Response contains error: ${jsonResponse['error']}');
            showDialogMsg("PAYMENT SUCCESSFUL", "Failed to start Vehicle, Contact your WhizzEV Team Lead");
          } else {
            callLambdaAPI2(jsonResponse['task_id']);
          }
        }
      } else {
        print('API Request failed with status code ${response.statusCode}');
        print('Response Body: ${response.body}');
        showDialogMsg("PAYMENT SUCCESSFUL", "Failed to start Vehicle, Contact your WhizzEV Team Lead");
      }
    } catch (e) {
      print('API Request Error: $e');
      showDialogMsg("PAYMENT SUCCESSFUL", "Failed to start Vehicle, Contact your WhizzEV Team Lead");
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
          print('API Response indicates non-SUCCESS state');
          showDialogMsg("PAYMENT SUCCESSFUL", "Failed to start Vehicle, Contact your WhizzEV Team Lead");
        } else {
          print('API Response: $jsonResponse');
          if (jsonResponse['data'] != null && jsonResponse['data']['status'] == 'failed') {
            showDialogMsg("PAYMENT SUCCESSFUL", "Failed to start Vehicle, Contact your WhizzEV Team Lead");
          } else {
            showDialogMsg("PAYMENT SUCCESSFUL", "Vechile Start Sucessfully");
            controller.updateVehicleIOT();
          }
        }
      } else {
        print('API Request failed with status code ${response.statusCode}');
        print('Response Body: ${response.body}');
        showDialogMsg("PAYMENT SUCCESSFUL", "Failed to start Vehicle, Contact your WhizzEV Team Lead");
      }
    } catch (e) {
      print('API Request Error: $e');
      showDialogMsg("PAYMENT SUCCESSFUL", "Failed to start Vehicle, Contact your WhizzEV Team Lead");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      resizeToAvoidBottomInset: false,
      backgroundColor: Color(0xFFF2F6FF), // Consistent background
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: true,
        leading: GestureDetector(
            onTap: () {
              Get.back();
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
          "Add Balance".tr,
          style: TextStyle(color: Color(0xFF172739), fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),
      body: isLoading1
          ? Center(child: CircularProgressIndicator())
          : Stack(
        children: [
          // --- AMBIENT BACKGROUND MESH (Same as Home) ---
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
          Center(
            child: SingleChildScrollView(
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // GLASS CARD
                    Container(
                      padding: EdgeInsets.symmetric(vertical: 30, horizontal: 20),
                      decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xFF4B72FC).withOpacity(0.15),
                              blurRadius: 25,
                              offset: Offset(0, 10),
                            )
                          ],
                          border: Border.all(color: Colors.white, width: 2)
                      ),
                      width: MediaQuery.of(context).size.width,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            "Enter Amount".tr,
                            style: TextStyle(color: Colors.grey[600], fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                          SizedBox(height: 20),

                          // AMOUNT INPUT ROW
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                "₹ ",
                                style: TextStyle(
                                    color: Color(0xFF172739),
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold),
                              ),
                              IntrinsicWidth(
                                child: TextFormField(
                                  autofocus: false,
                                  cursorColor: Color(0xFF4B72FC),
                                  controller: advancecontroller,
                                  style: TextStyle(
                                      fontSize: 40,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF172739)
                                  ),
                                  keyboardType: TextInputType.number,
                                  textAlign: TextAlign.center,
                                  decoration: InputDecoration(
                                      border: InputBorder.none,
                                      hintText: "0",
                                      hintStyle: TextStyle(color: Colors.grey[300], fontSize: 40),
                                      isDense: true,
                                      contentPadding: EdgeInsets.zero
                                  ),
                                ),
                              ),
                            ],
                          ),

                          Container(height: 1, width: 100, color: Colors.grey[300]),

                          SizedBox(height: 30),

                          // COUNTER BUTTONS
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildCounterButton(
                                  icon: Icons.remove,
                                  onTap: () {
                                    if (no > 0) {
                                      no = no - 1;
                                    }
                                    advanceAmount = no * (controller.storeRent.value as int);
                                    advancecontroller.text = advanceAmount.toString();
                                    setState(() {});
                                  }
                              ),

                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 25.0),
                                child: Column(
                                  children: [
                                    Text(
                                      "$no",
                                      style: TextStyle(color: Color(0xFF172739), fontSize: 32, fontWeight: FontWeight.bold),
                                    ),
                                    Text("Days", style: TextStyle(color: Colors.grey, fontSize: 12))
                                  ],
                                ),
                              ),

                              _buildCounterButton(
                                  icon: Icons.add,
                                  onTap: () {
                                    no = no + 1;
                                    advanceAmount = no * (controller.storeRent.value as int);
                                    advancecontroller.text = advanceAmount.toString();
                                    setState(() {});
                                  }
                              ),
                            ],
                          ),
                          SizedBox(height: 40),

                          // PAY NOW BUTTON
                          GestureDetector(
                            onTap: () async {
                              // --- LOGIC PRESERVED 100% ---
                              // Start payment flow
                              // Validate amount
                              final text = advancecontroller.text.trim();
                              if (text.isEmpty) {
                                print('invalid amount: empty');
                                showDialogMsg("Error", "Please enter an amount");
                                return;
                              }
                              num parsed;
                              try {
                                parsed = num.parse(text);
                              } catch (e) {
                                showDialogMsg("Error", "Enter a valid numeric amount");
                                return;
                              }
                              advanceAmount = parsed;
                              if (advanceAmount <= 0) {
                                showDialogMsg("Error", "Enter an amount greater than 0");
                                return;
                              }

                              var apiUrl = 'https://pay.easebuzz.in/payment/initiateLink';
                              String txnid = const Uuid().v1();
                              var hashInput = "VQPGSS2XLD|${txnid.toString()}|$advanceAmount|RiderRent|${controller.firstname.toString()}|${controller.email.toString()}|||||||||||EM3GOB5QJD";
                              var bytes = utf8.encode(hashInput);
                              var hash = sha512.convert(bytes);

                              var requestBody = {
                                'key': 'VQPGSS2XLD',
                                'txnid': txnid,
                                'amount': '$advanceAmount',
                                'productinfo': 'RiderRent',
                                'firstname': controller.firstname.toString(),
                                'phone': controller.mobile.toString(),
                                'email': controller.email.toString(),
                                'surl': 'http://localhost:3000/response',
                                'furl': 'http://localhost:3000/response',
                                'hash': hash.toString(),
                                'udf1': '',
                                'udf2': '',
                                'udf3': '',
                                'udf4': '',
                                'udf5': '',
                                'udf6': '',
                                'udf7': '',
                                'address1': '',
                                'address2': '',
                                'city': '',
                                'state': '',
                                'country': '',
                                'zipcode': '',
                                'payment category': '',
                              };
                              var body = Uri(queryParameters: requestBody).query;
                              try {
                                var response = await http.post(
                                  Uri.parse(apiUrl),
                                  headers: {
                                    'Accept': 'application/json',
                                    'Content-Type': 'application/x-www-form-urlencoded',
                                    'Cookie': 'Path=/',
                                  },
                                  body: body,
                                );

                                if (response.statusCode == 200) {
                                  var responseData = json.decode(response.body);
                                  var dataVariable = responseData['data'];
                                  print('Data Variable: $dataVariable');
                                  String accessKey = dataVariable;
                                  String payMode = "production";
                                  Object parameters = {
                                    "access_key": accessKey,
                                    "pay_mode": payMode
                                  };
                                  final paymentResponse = await _channel.invokeMethod("payWithEasebuzz", parameters);
                                  print('payment_response $paymentResponse');

                                  Map<dynamic, dynamic> responseData1 = paymentResponse as Map<dynamic, dynamic>;
                                  String head = responseData1['result'];
                                  Map<dynamic, dynamic> payment = responseData1['payment_response'];
                                  String mess = payment['error'] ?? '';
                                  String status = payment['status'] ?? '';
                                  print(head);
                                  print(mess);

                                  Get.snackbar(head, mess,
                                      titleText: Text(head, style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                                      messageText: Text(mess, style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600)),
                                      backgroundColor: status == 'success' ? Colors.blueAccent : Colors.red);

                                  if (status == 'success') {
                                    // 1) Create minimal settlement locally (do not mark it applied)
                                    await controller.addSettlement(txnid, advanceAmount, 'Advance Payment', 'Credited', 'Success', payment);
                                    // 2) Wait for server to mark settlement applied, then refresh authoritative advance
                                    final riderMobile = controller.mobile?.toString() ?? '';
                                    final riderId = await _findRiderIdByMobile(riderMobile);
                                    if (riderId != null) {
                                      final applied = await _waitForSettlementApplied(riderId, txnid, timeoutSeconds: 25);
                                      if (applied) {
                                        print('Settlement applied on server for txn $txnid');
                                      } else {
                                        print('Timeout waiting for settlement applied for txn $txnid');
                                      }
                                      // Refresh authoritative advance value anyway (either applied or timed out)
                                      await _refreshAdvanceFromServer(riderId);
                                    } else {
                                      print('Unable to find rider id for mobile ${controller.mobile}');
                                    }

                                    // Reset input and go home
                                    advanceAmount = 0;
                                    advancecontroller.clear();
                                    setState(() {
                                      Get.to(() => HomePage());
                                    });

                                    // Optionally start IOT call if amount now meets conditions (controller updated above)
                                    try {
                                      final intAdvance = controller.advanceAmount1.value?.toInt() ?? 0;
                                      if (controller.vehicleAssign.value != 'not assigned' && controller.vehicleAssign.value != null) {
                                        final unpaidLimit = -1 * (controller.unpaidLimit.value?.toInt() ?? 0) * (controller.storeRent.value?.toInt() ?? 0);
                                        if (intAdvance >= unpaidLimit) {
                                          if ((controller.deviceImei.value ?? '') != '' && controller.vehicleIOT.value == false) {
                                            print("Calling Lambda to resume vehicle");
                                            await callLambdaAPI();
                                          }
                                        }
                                      }
                                    } catch (e) {
                                      print('Error while checking IOT start conditions: $e');
                                    }
                                  } else {
                                    // Payment not successful - still persist settlement metadata
                                    await controller.addSettlement(txnid, 0, 'Advance Payment', 'Credited', head, payment);
                                  }
                                } else {
                                  print('API Call Failed with status code: ${response.statusCode}');
                                  print('Response Body: ${response.body}');
                                  showDialogMsg("Error", "Payment initiation failed. Try again.");
                                }
                              } catch (e) {
                                print('Error during payment initiation: $e');
                                showDialogMsg("Error", "Payment initiation error. Try again.");
                              }
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                  gradient: LinearGradient(colors: [Color(0xFF4B72FC), Color(0xFF2E5BFF)]),
                                  borderRadius: BorderRadius.circular(15),
                                  boxShadow: [
                                    BoxShadow(color: Color(0xFF4B72FC).withOpacity(0.4), blurRadius: 15, offset: Offset(0,8))
                                  ]
                              ),
                              height: 60,
                              width: double.infinity,
                              child: Center(
                                  child: Text(
                                    'Pay Now'.tr,
                                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                                  )),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),

      // Bottom Nav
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
          gapWidth: 100,
          leftCornerRadius: 32,
          rightCornerRadius: 32,
          notchSmoothness: NotchSmoothness.smoothEdge,
          onTap: (index) {
            setState(() {
              _bottomNavIndex = index;
              if (index == 0) {
                Get.to(HomePage());
              } else {
                Get.to(SettlementsScreen());
              }
              print(_bottomNavIndex);
            });
          },
          backgroundColor: Color(0xFF172739),
        ),
      ),

      // Floating Action Button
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
            showDialogMsg("Pankaj", "please make your payments");
          },
          child: Icon(Icons.qr_code_scanner_rounded, size: 30),
        ),
      ),
    );
  }

  // Helper widget for Counter Buttons
  Widget _buildCounterButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
            color: Color(0xFFF2F6FF),
            borderRadius: BorderRadius.circular(15),
            boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 5, offset: Offset(0,2))]
        ),
        height: 60,
        width: 60,
        child: Icon(icon, color: Color(0xFF4B72FC), size: 28),
      ),
    );
  }

  Future<String> showDialog(String head, String mess) async {
    var result = await Get.dialog<String>(
      WillPopScope(
        onWillPop: () async => false,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Center(
            child: Text(
              "IMPORTANT",
              style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                head,
                style: TextStyle(color: Colors.blue, fontWeight: FontWeight.w500, fontSize: 15),
              ),
              SizedBox(height: 10),
              Text(
                mess,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black, fontWeight: FontWeight.w400, fontSize: 14),
              ),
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
                    decoration: BoxDecoration(color: Color(0xFF172739), borderRadius: BorderRadius.circular(10)),
                    child: Text(
                      "OK",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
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

  Future<void> showDialogMsg(String head, String mess) async {
    await Get.dialog(
      WillPopScope(
        onWillPop: () async => false,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Center(
            child: Text(
              head,
              style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                mess,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black, fontWeight: FontWeight.w400, fontSize: 14),
              ),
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
                    decoration: BoxDecoration(color: Color(0xFF172739), borderRadius: BorderRadius.circular(10)),
                    child: Text(
                      "OK",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}