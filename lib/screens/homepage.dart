import 'dart:convert';
import 'dart:io';
import 'dart:ui';
import 'package:url_launcher/url_launcher.dart';

import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:crypto/crypto.dart';
import 'package:fast_contacts/fast_contacts.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:uuid/uuid.dart';
import 'package:whizz_ev/constants.dart';
import 'package:whizz_ev/controllers/attendence_controller.dart';
import 'package:whizz_ev/controllers/firestore_methods.dart';
import 'package:whizz_ev/controllers/settlementController.dart';
import 'package:whizz_ev/screens/advancePayment.dart';
import 'package:whizz_ev/screens/changeLanguageScreen.dart';
import 'package:whizz_ev/screens/daily_updatedashboard.dart';
import 'package:whizz_ev/screens/edit_profile.dart';
import 'package:whizz_ev/screens/faq_screen.dart';
import 'package:whizz_ev/screens/kyc_screen.dart';
import 'package:whizz_ev/screens/notification_screen.dart';

import 'package:whizz_ev/screens/settlement_screen.dart';
import 'package:whizz_ev/services/notification.dart';
import 'package:whizz_ev/widgets/button.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static final MethodChannel _channel = MethodChannel('easebuzz');
  final NotificationController _addData = Get.put(NotificationController());
  final AttendanceController attendanceController =
  Get.put(AttendanceController());
  final SettlementController controller = Get.put(SettlementController());
  final _controller = PageController();
  String? access_key;
  String? customer_authentication_id;
  int currentIndex = 0;
  final String _scanBarcode = "";
  bool isSelected = false;
  List<IconData> iconList = [
    Icons.dashboard_rounded,
    Icons.account_balance_wallet_rounded,
  ];
  List<String> iconname = ["Home", "Settlements"];
  int _bottomNavIndex = 0;
  List<Contact> _contacts = const [];
  final TextEditingController upiID = TextEditingController();
  String? _text;
  bool _isLoading = false;
  bool _notificationsEnabled = false;
  DateTime latesteveningattendancedate = DateTime(1900);
  DateTime latestmorningattendancedate = DateTime(1900);
  DateTime latestdailyupdatedate = DateTime(1900);
  bool _h = false;
  bool _a = false;
  bool _d = false;
  var notifyHelper;

  // Robust Fallback URL for profile (using Firebase URL from your original code)
  final String defaultProfileUrl = 'https://firebasestorage.googleapis.com/v0/b/councellingapp-10dca.appspot.com/o/profilePics%2Fimg_15.png?alt=media&token=9fe48619-dea3-4d06-8d96-f75cf584abaf';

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

  @override
  void initState() {
    super.initState();
    _isAndroidPermissionGranted();
    _requestPermissions();
    _configureDidReceiveLocalNotificationSubject();
    _configureSelectNotificationSubject();
    notifyHelper = NotificationService();
    _addData.fetchProfileData();
    fetchData();
  }

  Future<void> _isAndroidPermissionGranted() async {
    if (Platform.isAndroid) {
      final bool granted = await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
          ?.areNotificationsEnabled() ??
          false;

      setState(() {
        _notificationsEnabled = granted;
      });
    }
  }

  Future<void> _requestPermissions() async {
    if (Platform.isIOS || Platform.isMacOS) {
      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    } else if (Platform.isAndroid) {
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
      flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

      final bool? granted =
      await androidImplementation?.requestNotificationsPermission();
      setState(() {
        _notificationsEnabled = granted ?? false;
      });
    }
  }

  void _configureDidReceiveLocalNotificationSubject() {
    didReceiveLocalNotificationStream.stream
        .listen((ReceivedNotification receivedNotification) async {
      await showDialog(
        context: context,
        builder: (BuildContext context) => CupertinoAlertDialog(
          title: receivedNotification.title != null
              ? Text(receivedNotification.title!)
              : null,
          content: receivedNotification.body != null
              ? Text(receivedNotification.body!)
              : null,
          actions: <Widget>[
            CupertinoDialogAction(
              isDefaultAction: true,
              onPressed: () async {
                Navigator.of(context, rootNavigator: true).pop();
              },
              child: const Text('Ok'),
            )
          ],
        ),
      );
    });
  }

  void _configureSelectNotificationSubject() {
    selectNotificationStream.stream.listen((String? payload) async {});
  }

  Future<void> loadContacts() async {
    try {
      await Permission.contacts.request();
      _isLoading = true;
      if (mounted) setState(() {});
      final sw = Stopwatch()..start();
      _contacts = await FastContacts.getAllContacts();
      sw.stop();
      for (int i = 0; i < _contacts.length; i++) {
        print(
            'Contacts: ${_contacts[i].phones.map((e) => e.number)}\nTook: ${sw.elapsedMilliseconds}ms');
      }
    } on PlatformException catch (e) {
      print('Failed to get contacts:\n${e.details}');
    } finally {
      _isLoading = false;
    }
    if (!mounted) return;
    setState(() {});
  }

  Future<void> getLatestEveningCaptureDate() async {
    await attendanceController.fetchAttendanceData1();
    await attendanceController.fetchAttendanceData();
    await attendanceController.fetchDailyUpdateData();
    final List<QueryDocumentSnapshot<Map<String, dynamic>>> attendanceData =
        attendanceController.attendanceData1;
    for (final doc in attendanceData) {
      final captureDateTime = DateTime.parse(doc['captureDateTime']);

      if (captureDateTime.isAfter(latesteveningattendancedate)) {
        latesteveningattendancedate = captureDateTime;
      }
    }
    final List<QueryDocumentSnapshot<Map<String, dynamic>>> attendanceData1 =
        attendanceController.attendanceData;
    for (final doc in attendanceData1) {
      final captureDateTime1 = DateTime.parse(doc['captureDateTime']);

      if (captureDateTime1.isAfter(latestmorningattendancedate)) {
        latestmorningattendancedate = captureDateTime1;
      }
    }

    final List<QueryDocumentSnapshot<Map<String, dynamic>>> dailyUpdateData =
        attendanceController.dailyUpdateData;
    for (final doc in dailyUpdateData) {
      if (doc.data().containsKey('captureDateTime')) {
        final captureDateTime2 = DateTime.parse(doc.data()['captureDateTime']);

        if (captureDateTime2.isAfter(latestdailyupdatedate)) {
          latestdailyupdatedate = captureDateTime2;
        }
      }
    }
  }

  Future<void> getscreendata() async {
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    if ((latestmorningattendancedate.year == latesteveningattendancedate.year &&
        latestmorningattendancedate.month ==
            latesteveningattendancedate.month &&
        latestmorningattendancedate.day ==
            latesteveningattendancedate.day) ||
        (latestmorningattendancedate.year == todayDate.year &&
            latestmorningattendancedate.month == todayDate.month &&
            latestmorningattendancedate.day == todayDate.day)) {
      if ((latestdailyupdatedate.year == latesteveningattendancedate.year &&
          latestdailyupdatedate.month ==
              latesteveningattendancedate.month &&
          latestdailyupdatedate.day == latesteveningattendancedate.day) ||
          (latesteveningattendancedate.year == todayDate.year &&
              latesteveningattendancedate.month == todayDate.month &&
              latesteveningattendancedate.day == todayDate.day)) {
        _h = true;
      } else {
        if ((latestmorningattendancedate.day !=
            latesteveningattendancedate.day)) {
          _a = true;
        } else {
          if ((latestdailyupdatedate.day != latesteveningattendancedate.day)) {
            _d = true;
          }
        }
      }
    } else {
      if ((latestmorningattendancedate.day !=
          latesteveningattendancedate.day)) {
        _a = true;
      } else {
        if ((latestdailyupdatedate.day != latesteveningattendancedate.day)) {
          _d = true;
        }
      }
    }
  }

  final DateTime now = DateTime.now();
  bool isLoading1 = false;
  int totalRentDue = 0;

  Future<String> fetchData() async {
    setState(() {
      isLoading1 = true;
    });
    try {
      controller.updateCurrentTime();
      await controller.fetchRentPrice();
      print(
          "DEBUG: After fetch, advanceAmount1 is: ${controller.advanceAmount1.value}");

      await controller.fetchallBanner();
      await controller.startCountdown();
      setState(() {
        isLoading1 = false;
      });
      return "Data fetched successfully";
    } catch (e) {
      print("Error in fetchData(): $e");
      setState(() {
        isLoading1 = false;
      });
      return "An error occurred during data fetching";
    }
  }

  void _showBottomSheet(BuildContext context) {
    showModalBottomSheet(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        constraints: BoxConstraints(
          maxWidth: double.infinity,
        ),
        context: context,
        builder: (context) {
          return ListView(
            children: [
              Container(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Container(
                    height: 52,
                    padding: EdgeInsets.only(left: 14),
                    margin: EdgeInsets.only(top: 8.0),
                    decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey, width: 1.0),
                        borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            autofocus: false,
                            cursorColor: Get.isDarkMode
                                ? Colors.grey[100]
                                : Colors.grey[700],
                            controller: upiID,
                            style: subTitleStyle,
                            keyboardType: TextInputType.text,
                            decoration: InputDecoration(
                              hintText: 'Enter your Upi id',
                              hintStyle: subTitleStyle,
                              focusedBorder: UnderlineInputBorder(
                                  borderSide: BorderSide(
                                      color:
                                      Theme.of(context).colorScheme.surface,
                                      width: 0)),
                              enabledBorder: UnderlineInputBorder(
                                  borderSide: BorderSide(
                                      color:
                                      Theme.of(context).colorScheme.surface,
                                      width: 0)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )),
              SizedBox(
                height: 30,
              ),
              Container(
                  margin: EdgeInsets.only(bottom: 30),
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: MyButton(
                    label: 'Proceed',
                    onTap: () async {},
                  ))
            ],
          );
        });
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    return _bottomNavIndex == 0
        ? Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      resizeToAvoidBottomInset: false,
      backgroundColor: Color(0xFFF2F6FF),
      body: isLoading1
          ? Center(child: CircularProgressIndicator())
          : Stack(
        children: [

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
                  color: Color(0xFF4B72FC).withOpacity(0.3),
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
                  color: Colors.purple.withOpacity(0.2),
                ),
              ),
            ),
          ),


          ListView(
            padding: EdgeInsets.only(
                top: 50, left: 16, right: 16, bottom: 100),
            children: [

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Builder(
                    builder: (context) => GestureDetector(
                      onTap: () => Scaffold.of(context).openDrawer(),
                      child: Container(
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: Color(0xFF4B72FC), width: 2)),
                        child: Obx(
                              () => CachedNetworkImage(
                            imageUrl: _addData.profilepic.value != null && _addData.profilepic.value!.isNotEmpty
                                ? _addData.profilepic.value!
                                : defaultProfileUrl,
                            imageBuilder: (context, imageProvider) => CircleAvatar(
                              radius: 25,
                              backgroundColor: Colors.white,
                              backgroundImage: imageProvider,
                            ),
                            placeholder: (context, url) => CircleAvatar(
                              radius: 25,
                              backgroundColor: Colors.white,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            errorWidget: (context, url, error) => CircleAvatar(
                              radius: 25,
                              backgroundColor: Colors.white,
                              backgroundImage: NetworkImage(defaultProfileUrl),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Image(
                    image: AssetImage('assets/img_6.png'),
                    height: 50,
                    width: 100,
                  ),
                  GestureDetector(
                    onTap: () {
                      Get.to(() => NotificationScreen());
                    },
                    child: Container(
                      height: 50,
                      width: 50,
                      decoration: BoxDecoration(
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                                color: Colors.grey.withOpacity(0.1),
                                blurRadius: 10,
                                offset: Offset(0, 5))
                          ],
                          borderRadius: BorderRadius.circular(15)),
                      child: Icon(
                        Icons.notifications_rounded,
                        color: Color(0xFF4B72FC),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),


              controller.auto_debit_access_key.value != null
                  ? const SizedBox()
                  : GestureDetector(
                  onTap: () async {
                    try {
                      // 1. Show Loading Indicator
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (context) => const Center(child: CircularProgressIndicator()),
                      );

                      // 2. Generate a unique ID for this attempt
                      final String txnid = const Uuid().v1().replaceAll('-', '').substring(0, 30);

                      // 3. Gather Rider Data
                      final String userMobile = controller.mobile.toString().trim();
                      final String userEmail = controller.email.toString().trim();
                      final String userFirstName = controller.firstname.toString().trim();

                      // 4. Call YOUR Secure Firebase Cloud Function
                      // ⚠️ REPLACE THIS URL with the actual URL from your Firebase deployment
                      final String cloudFunctionUrl = 'https://generateeasebuzzaccesskey-mtev7altjq-el.a.run.app';

                      final response = await http.post(
                        Uri.parse(cloudFunctionUrl),
                        headers: {'Content-Type': 'application/json'},
                        body: jsonEncode({
                          "txnid": txnid,
                          "email": userEmail,
                          "firstname": userFirstName,
                          "phone": userMobile,
                        }),
                      );

                      final responseData = json.decode(response.body);

                      // Close the loading indicator
                      Navigator.pop(context);

                      // 5. If Firebase successfully got the key from Easebuzz
                      if (response.statusCode == 200 && responseData['success'] == true) {
                        final String accessKey = responseData['access_key'];

                        // PRODUCTION PAYMENT URL
                        final Uri url = Uri.parse('https://pay.easebuzz.in/pay/$accessKey');

                        print("🔗 Launching: $url");
                        await launchUrl(url, mode: LaunchMode.externalApplication);

                        if (context.mounted) {
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (context) => AlertDialog(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              title: const Text("Setup AutoPay", style: TextStyle(fontWeight: FontWeight.bold)),
                              content: const Text("Please complete the Mandate setup in your browser. Click 'Done' once you see the success screen."),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    Get.to(() => const HomePage());
                                  },
                                  child: const Text("Done", style: TextStyle(fontWeight: FontWeight.bold)),
                                )
                              ],
                            ),
                          );
                        }
                      } else {
                        print("❌ ERROR: ${response.body}");
                        showDialogMsg("Error", "Could not initiate AutoPay setup. Please try again.");
                      }
                    } catch (e) {
                      Navigator.pop(context); // Close loading indicator on exception
                      print("❌ EXCEPTION: $e");
                      showDialogMsg("Error", "An unexpected error occurred.");
                    }
                  },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  margin: const EdgeInsets.symmetric(horizontal: 1),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFFFF512F), Color(0xFFDD2476)]),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [BoxShadow(color: Colors.red.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))],
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Action Required", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w500)),
                          Text('Verify your UPI ID', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                      Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16)
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              SizedBox(height: 20),


              Obx(() {
                bool isOverLimit = (-1 *
                    (controller.unpaidLimit.value?.toInt() ?? 0) *
                    (controller.storeRent.value?.toInt() ?? 0)) >
                    (controller.advanceAmount1.value?.toInt() ?? 0);
                bool isCritical = (-1 *
                    (controller.unpaidLimit.value?.toInt() ?? 0 - 3) *
                    (controller.storeRent.value?.toInt() ?? 0) >
                    (controller.advanceAmount1.value?.toInt() ?? 0) ||
                    controller.vehicleAssign.value == 'not assigned');

                List<Color> cardColors = isOverLimit
                    ? (isCritical
                    ? [Colors.redAccent, Colors.red]
                    : [Colors.yellow, Colors.yellowAccent])
                    : [const Color(0xFF0098FF), const Color(0xFF013AFD)];

                Color textColor = isOverLimit && !isCritical ? Colors.black : Colors.white;


                Color buttonTextColor;
                if(isOverLimit) {
                  if(isCritical) {
                    buttonTextColor = Colors.red;
                  } else {
                    buttonTextColor = Colors.black87;
                  }
                } else {
                  buttonTextColor = const Color(0xFF4B72FC);
                }

                return Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: cardColors,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: cardColors[0].withOpacity(0.4),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        )
                      ],
                      borderRadius: BorderRadius.circular(30)),
                  width: MediaQuery.of(context).size.width,
                  child: Padding(
                    padding: const EdgeInsets.all(25.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Due Balance".tr,
                              style: TextStyle(
                                  color: textColor.withOpacity(0.85), fontSize: 16),
                            ),
                            Icon(Icons.account_balance_wallet,
                                color: textColor.withOpacity(0.85))
                          ],
                        ),
                        const SizedBox(height: 25),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Obx(() => Text(
                              (controller.advanceAmount1.value?.toInt() ?? 0) < 0
                                  ? "Rs. ${(-1 * (controller.advanceAmount1.value?.toInt() ?? 0)).toString()}"
                                  : "Rs. 0",
                              style: TextStyle(
                                  color: textColor,
                                  fontSize: 40,
                                  fontWeight: FontWeight.bold),
                            )),
                            Obx(() {
                              return Text(
                                "${controller.days}d : ${controller.hours}h : ${controller.minutes}m left",
                                style: TextStyle(
                                  color: textColor.withOpacity(0.85),
                                  fontSize: 14,
                                  fontFamily: 'Courier',
                                  fontWeight: FontWeight.bold,
                                ),
                              );
                            }),
                          ],
                        ),
                        const SizedBox(height: 30),
                        GestureDetector(
                          onTap: () async {
                            if ((controller.advanceAmount1.value?.toInt() ?? 0) >= 0) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("invalid amount")));
                            } else {
                              int totalRentDue = -1 * controller.advanceAmount1.value!.toInt();
                              String txnid = const Uuid().v1();


                              var bytes = utf8.encode(
                                  "VQPGSS2XLD|${txnid.toString()}|${totalRentDue.toString()}|RiderRent|${controller.firstname.toString()}|${controller.email.toString()}|||||||||||EM3GOB5QJD");
                              var hash = sha512.convert(bytes);

                              var requestBody = {
                                'key': 'VQPGSS2XLD',
                                'txnid': txnid,
                                'amount': totalRentDue.toString(),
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
                                  Uri.parse('https://pay.easebuzz.in/payment/initiateLink'),
                                  headers: {
                                    'Accept': 'application/json',
                                    'Content-Type': 'application/x-www-form-urlencoded',
                                    'Cookie': 'Path=/',
                                  },
                                  body: body,
                                );

                                if (response.statusCode == 200) {
                                  var responseData = json.decode(response.body);
                                  String accessKey = responseData['data'];


                                  Object parameters = {
                                    "access_key": accessKey,
                                    "pay_mode": "production"
                                  };

                                  final paymentResponse = await _channel.invokeMethod(
                                      "payWithEasebuzz", parameters);

                                  Map<dynamic, dynamic> responseData1 =
                                  paymentResponse as Map<dynamic, dynamic>;
                                  String head = responseData1['result'];
                                  Map<dynamic, dynamic> payment =
                                  responseData1['payment_response'];
                                  String mess = payment['error_Message'] ?? payment['error'] ?? 'Completed';
                                  String? status = payment['status'] ?? head;

                                  bool isSuccess = status!.toLowerCase().contains('success');

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(mess),
                                      backgroundColor: isSuccess ? Colors.green : Colors.red,
                                    ),
                                  );

                                  if (isSuccess) {
                                    await controller.addSettlement(
                                        txnid,
                                        totalRentDue.toDouble(),
                                        'Payment',
                                        'Credited',
                                        'Success',
                                        payment);
                                    await controller.updateAdvance(0);

                                    if (controller.vehicleAssign.value != 'not assigned' &&
                                        controller.vehicleAssign.value != null) {
                                      if (controller.deviceImei.value != null &&
                                          controller.vehicleIOT.value == false) {
                                        await callLambdaAPI();
                                      }
                                    }
                                  } else {
                                    await controller.addSettlement(
                                        txnid, 0, 'Payment', 'Credited', head, payment);
                                  }
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Server error"), backgroundColor: Colors.red));
                                }
                              } catch (e) {
                                print("Payment Error: $e");
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Something went wrong"), backgroundColor: Colors.red));
                              }
                            }
                          },

                          child: Container(
                            decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(15)),
                            height: 55,
                            width: MediaQuery.of(context).size.width,
                            child: Center(
                              child: Text(
                                'Pay Now'.tr,
                                style: TextStyle(
                                    color: buttonTextColor,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),


              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: AnimatedCard(
                      onPressed: () {
                        Get.to(() => Advancepayment());
                      },
                      child: Container(
                        height: 200,
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(
                                  color:
                                  Colors.grey.withOpacity(0.05),
                                  blurRadius: 15,
                                  offset: Offset(0, 5))
                            ]),
                        child: Stack(
                          children: [
                            Positioned(
                                bottom: -10,
                                right: -10,
                                child: Icon(Icons.wallet,
                                    size: 100,
                                    color: Color(0xFFF2F6FF))),
                            Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                        color: Color(0xFFF2F6FF),
                                        borderRadius:
                                        BorderRadius.circular(
                                            10)),
                                    child: Icon(
                                        Icons
                                            .account_balance_wallet,
                                        color: Color(0xFF4B72FC)),
                                  ),
                                  Spacer(),
                                  Text(
                                    "Advance Status".tr,
                                    style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey[700]),
                                  ),
                                  SizedBox(height: 5),
                                  Obx(() => Text(
                                      (controller.advanceAmount1
                                          .value
                                          ?.toInt() ??
                                          0) >
                                          0
                                          ? "Rs. ${controller.advanceAmount1.value.toString()}"
                                          : "Rs. 0",
                                      style: TextStyle(
                                          fontSize: 22,
                                          fontWeight:
                                          FontWeight.w800,
                                          color:
                                          Color(0xff8CD253)))),
                                  SizedBox(height: 5),
                                  Row(
                                    children: [
                                      Text("Tap to add",
                                          style: TextStyle(
                                              color:
                                              Colors.grey[600],
                                              fontSize: 12)),
                                      Icon(Icons.arrow_right_alt,
                                          size: 14,
                                          color: Colors.grey[600])
                                    ],
                                  )
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 15),
                  Expanded(
                    child: AnimatedCard(
                      onPressed: () {
                        if (controller.vehicleAssign.value ==
                            'not assigned' ||
                            controller.vehicleAssign.value ==
                                null) {
                          Get.snackbar(
                              "Attention", "Vehicle not assigned");
                        } else {
                          Get.to(() => DailyUpdateScreen());
                        }
                      },
                      child: Container(
                        height: 200,
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(
                                  color:
                                  Colors.grey.withOpacity(0.05),
                                  blurRadius: 15,
                                  offset: Offset(0, 5))
                            ]),
                        child: Stack(
                          children: [
                            Positioned(
                                bottom: -10,
                                right: -10,
                                child: Icon(Icons.electric_scooter,
                                    size: 100,
                                    color: Color(0xFFF2F6FF))),
                            Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                        color: Color(0xFFF2F6FF),
                                        borderRadius:
                                        BorderRadius.circular(
                                            10)),
                                    child: Icon(
                                        Icons.electric_scooter,
                                        color: Color(0xFF4B72FC)),
                                  ),
                                  Spacer(),
                                  Text(
                                    "Vehicle Status".tr,
                                    style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey[700]),
                                  ),
                                  SizedBox(height: 5),
                                  Obx(() => Text(
                                      controller.vehicleAssign
                                          .value ??
                                          'not assigned',
                                      style: TextStyle(
                                          fontSize: 22,
                                          fontWeight:
                                          FontWeight.w800,
                                          color: controller
                                              .vehicleAssign
                                              .value ==
                                              'not assigned' ||
                                              controller
                                                  .vehicleAssign
                                                  .value ==
                                                  null
                                              ? Colors.redAccent
                                              : Color(
                                              0xff8CD253)))),
                                  SizedBox(height: 5),
                                  Row(
                                    children: [
                                      Text("Daily Entry",
                                          style: TextStyle(
                                              color:
                                              Colors.grey[600],
                                              fontSize: 12)),
                                      Icon(Icons.arrow_right_alt,
                                          size: 14,
                                          color: Colors.grey[600])
                                    ],
                                  )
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
              SizedBox(height: 25),

              // *** FIXED BANNER WITH LOCAL FALLBACK ***
              Text("Latest Updates",
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF172739))),
              SizedBox(height: 15),
              Container(
                margin: EdgeInsets.only(bottom: 20),
                child: Column(
                  children: [
                    SizedBox(
                      height: 170,
                      child: Obx(() {
                        final bannerUrl = controller.bannerpic.value;
                        // Debug output
                        print('CURRENT BANNER URL: $bannerUrl');

                        return PageView.builder(
                          controller: _controller,
                          itemCount: 1,
                          itemBuilder: (BuildContext context, int index) {
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  isSelected = !isSelected;
                                });
                              },
                              child: CachedNetworkImage(
                                imageUrl: (bannerUrl != null && bannerUrl.isNotEmpty)
                                    ? bannerUrl
                                    : "https://invalid-url-to-trigger-error.com", // Force error widget if null

                                // 1. Success Builder
                                imageBuilder: (context, imageProvider) => Container(
                                  margin: EdgeInsets.symmetric(horizontal: 5),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                          color: Colors.black12,
                                          blurRadius: 10,
                                          offset: Offset(0, 5))
                                    ],
                                    image: DecorationImage(
                                      image: imageProvider,
                                      fit: BoxFit.fill,
                                    ),
                                  ),
                                ),

                                // 2. Loading Placeholder
                                placeholder: (context, url) => Container(
                                  margin: EdgeInsets.symmetric(horizontal: 5),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[200],
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Center(child: CircularProgressIndicator()),
                                ),

                                // 3. Error / Fallback Widget (THE FIX)
                                errorWidget: (context, url, error) {
                                  return Container(
                                    margin: EdgeInsets.symmetric(horizontal: 5),
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(20),
                                        gradient: LinearGradient(
                                          colors: [Color(0xFF4B72FC), Color(0xFF2E5BFF)],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                        boxShadow: [
                                          BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0,5))
                                        ]
                                    ),
                                    child: Stack(
                                      children: [
                                        Positioned(
                                          right: -20, bottom: -20,
                                          child: Icon(Icons.flash_on, size: 100, color: Colors.white.withOpacity(0.2)),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.all(20.0),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text("WhizzEV Updates", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                                              SizedBox(height: 5),
                                              Text("Check here for latest offers", style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14)),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        );
                      }),
                    ),
                    SizedBox(height: 15),
                    SmoothPageIndicator(
                      controller: _controller,
                      count: 3,
                      effect: ExpandingDotsEffect(
                          activeDotColor: Color(0xFF4B72FC),
                          dotColor: Colors.grey.shade300,
                          dotHeight: 8,
                          dotWidth: 8),
                    )
                  ],
                ),
              ),
            ],
          ),
        ],
      ),

      // BOTTOM NAV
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
                  color:
                  isActive ? Colors.white : Colors.white.withOpacity(0.6),
                ),
                const SizedBox(height: 4),
                Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      iconname[index].tr,
                      style: TextStyle(
                        fontSize: 12,
                        color: isActive
                            ? Colors.white
                            : Colors.white.withOpacity(0.6),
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
            });
          },
          backgroundColor: Color(0xFF172739),
        ),
      ),

      // DRAWER
      drawer: SizedBox(
        width: MediaQuery.of(context).size.width * 0.85,
        child: Drawer(
          child: Container(
            color: Colors.white,
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.only(
                      top: 60, left: 20, right: 20, bottom: 30),
                  decoration: BoxDecoration(
                    color: Color(0xFF172739),
                    borderRadius: BorderRadius.only(
                        bottomRight: Radius.circular(50)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: () {
                              Get.back();
                            },
                            child: Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10)),
                              child: Icon(Icons.close,
                                  color: Colors.white, size: 20),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20),
                      Obx(() => CachedNetworkImage(
                        imageUrl: _addData.profilepic.value != null && _addData.profilepic.value!.isNotEmpty
                            ? _addData.profilepic.value!
                            : defaultProfileUrl,
                        imageBuilder: (context, imageProvider) => CircleAvatar(
                          radius: 35,
                          backgroundColor: Colors.white,
                          backgroundImage: imageProvider,
                        ),
                        placeholder: (context, url) => CircleAvatar(
                          radius: 35,
                          backgroundColor: Colors.white,
                          child: CircularProgressIndicator(),
                        ),
                        errorWidget: (context, url, error) => CircleAvatar(
                          radius: 35,
                          backgroundColor: Colors.white,
                          backgroundImage: NetworkImage(defaultProfileUrl),
                        ),
                      )),
                      SizedBox(height: 15),
                      Obx(() => Text(
                        _addData.name.value ?? "Name".tr,
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold),
                      )),
                      SizedBox(height: 5),
                      GestureDetector(
                        onTap: () {
                          Get.to(() => EditProfile());
                        },
                        child: Text(
                          "Edit Profile >",
                          style: TextStyle(
                              color: Color(0xFF4B72FC),
                              fontWeight: FontWeight.w600,
                              fontSize: 14),
                        ),
                      )
                    ],
                  ),
                ),
                SizedBox(height: 20),
                // DRAWER ITEMS...
                ListTile(
                  leading:
                  Icon(Icons.help_outline, color: Color(0xFF172739)),
                  title: Text('FAQs'.tr,
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w500)),
                  onTap: () {
                    Get.to(() => FaqScreen());
                  },
                ),
                ListTile(
                  leading: Icon(Icons.history, color: Color(0xFF172739)),
                  title: Text('Settlements'.tr,
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w500)),
                  onTap: () {
                    Get.back();
                    Get.to(() => SettlementsScreen());
                  },
                ),
                ListTile(
                  leading: Icon(Icons.calendar_today,
                      color: Color(0xFF172739)),
                  title: Text('Attendance'.tr,
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w500)),
                  onTap: () {
                    if (controller.vehicleAssign.value ==
                        'not assigned' ||
                        controller.vehicleAssign.value == null) {
                      Get.snackbar("Attention", "Vehicle not assigned");
                    } else {
                      Get.to(() => DailyUpdateScreen());
                    }
                  },
                ),
                ListTile(
                  leading: Icon(Icons.verified_user_outlined,
                      color: Color(0xFF172739)),
                  title: Text('KYC'.tr,
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w500)),
                  onTap: () {
                    Get.to(KycScreen());
                  },
                ),
                ListTile(
                  leading:
                  Icon(Icons.language, color: Color(0xFF172739)),
                  title: Text('Languages'.tr,
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w500)),
                  onTap: () {
                    Get.to(() => ChangeLanguage());
                  },
                ),
                ListTile(
                  leading: Icon(Icons.emergency, color: Colors.red),
                  title: Text('Emergency Contact'.tr,
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.red)),
                  onTap: () async {
                    FlutterPhoneDirectCaller.callNumber(
                        attendanceController.emergencyContact.value
                            .toString());
                  },
                ),
                Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Divider()),
                ListTile(
                  leading: Icon(Icons.logout, color: Colors.grey),
                  title: Text('Log Out'.tr,
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey)),
                  onTap: () {
                    authController.logout();
                  },
                ),
              ],
            ),
          ),
        ),
      ),

      // FAB
      floatingActionButtonLocation:
      FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Container(
        height: 70,
        width: 70,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
              colors: [Color(0xFF4B72FC), Color(0xFF2E5BFF)]),
          boxShadow: [
            BoxShadow(
                color: Color(0xFF4B72FC).withOpacity(0.4),
                blurRadius: 15,
                offset: Offset(0, 8))
          ],
        ),
        child: FloatingActionButton(
          backgroundColor: Colors.transparent,
          elevation: 0,
          onPressed: () async {
            controller.fetchallSettlements();
          },
          child: Icon(Icons.qr_code_scanner_rounded, size: 30),
        ),
      ),
    )
        : SettlementsScreen();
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
              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                mess,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w400, fontSize: 14),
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
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                        color: const Color(0xFF172739),
                        borderRadius: BorderRadius.circular(10)
                    ),
                    child: const Text(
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
  Future<String> showdialog(String head, String mess) async {
    var result = await Get.dialog<String>(
      WillPopScope(
        onWillPop: () async => false,
        child: AlertDialog(
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Center(
            child: Text(
              "IMPORTANT",
              style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 18),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                head,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.w500,
                  fontSize: 15,
                ),
              ),
              SizedBox(height: 10),
              Text(
                mess,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w400,
                    fontSize: 14),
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
                    decoration: BoxDecoration(
                        color: Color(0xFF172739),
                        borderRadius: BorderRadius.circular(10)),
                    child: Text(
                      "OK",
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );

    return result ?? ""; // Return an empty string if the result is null.
  }
}

// Keeping original Custom Painters at the bottom to prevent compilation errors if referenced elsewhere
// even if replaced in UI by modern containers
class BNBCustomPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = Colors.grey.shade50
      ..style = PaintingStyle.fill;

    Path path = Path();
    path.moveTo(0, 45); // Start
    path.quadraticBezierTo(size.width * 0, 0, size.width * 0.20, 0);
    path.lineTo(size.width * 0.20, 0);
    path.lineTo(size.width * 0.37, 0);
    path.quadraticBezierTo(size.width * 0.39, 0, size.width * 0.45, 5);
    path.lineTo(size.width * 0.45, 5);
    path.lineTo(size.width * 0.68, 20);
    path.lineTo(size.width * 0.65, 20);
    path.lineTo(size.width * 1, 20);
    path.lineTo(size.width * 1, 20);
    path.lineTo(size.width, 20);
    path.lineTo(size.width, size.height * 0.8);
    path.quadraticBezierTo(
        size.width * 1, size.height * 1, size.width * 0.8, size.height * 1);
    path.lineTo(size.width * 1, size.height);
    path.lineTo(size.width * 0.2, size.height);
    path.quadraticBezierTo(
        size.width * 0, size.height * 1, size.width * 0, size.height * 0.8);
    path.lineTo(size.width * 0, size.height * 0.8);
    path.lineTo(size.width * 0, size.height * 0);
    canvas.drawShadow(path, Colors.black, 5, true);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return false;
  }
}

class BNBCustomPainter1 extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = Color(0xFF0099FF)
      ..style = PaintingStyle.fill;

    Path path = Path();
    // Start
    path.lineTo(0, 0);
    path.lineTo(size.width * 1, 0);
    path.lineTo(size.width * 1, 0);
    path.lineTo(size.width * 1, size.height * 0.85);
    path.quadraticBezierTo(
        size.width * 0.5, size.height * 1, size.width * 0, size.height * 0.85);
    path.lineTo(0, size.height * 0.85);
    path.lineTo(0, 0);
    canvas.drawShadow(path, Colors.black, 5, true);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return false;
  }
}

class AnimatedCard extends StatefulWidget {
  final Widget child;
  final VoidCallback onPressed;

  const AnimatedCard({required this.child, required this.onPressed, Key? key})
      : super(key: key);

  @override
  State<AnimatedCard> createState() => _AnimatedCardState();
}

class _AnimatedCardState extends State<AnimatedCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onPressed();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          // Logic moved to parent
          child: widget.child,
        ),
      ),
    );
  }
}