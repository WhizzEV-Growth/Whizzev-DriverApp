import 'dart:async';

import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fast_contacts/fast_contacts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:whizz_ev/api/firebaseapi.dart';
import 'package:whizz_ev/constants.dart';
import 'package:whizz_ev/controllers/attendence_controller.dart';
import 'package:whizz_ev/controllers/firestore_methods.dart';
import 'package:whizz_ev/screens/boardingPage.dart';
import 'package:whizz_ev/screens/camera_screen2.dart';
import 'package:whizz_ev/screens/homepage.dart';
import 'package:whizz_ev/screens/intro_1.dart';
import 'package:whizz_ev/screens/login_page.dart';
import 'package:whizz_ev/screens/rejectedScreen.dart';
import 'package:whizz_ev/screens/update_dailytaskscreen1.dart';
import 'package:whizz_ev/services/notification.dart';

class AuthController extends GetxController
    with GetSingleTickerProviderStateMixin {
  RxBool isLoading = false.obs;
  static AuthController instance = Get.find();
  var showPrefix = false.obs;
  var isLogin = true;
  var phoneNo = "".obs;
  var otp = "".obs;
  var isOtpSent = false.obs;
  var resendAfter = 30.obs;
  var resendOTP = false.obs;
  var firebaseVerificationId = "";
  var statusMessage = "".obs;
  var statusMessageColor = Colors.black.obs;
  var timer;
  SharedPreferences? prefs;
  // String uniqueId = "";
  DateTime latesteveningattendancedate = DateTime(1900);
  DateTime latestmorningattendancedate = DateTime(1900);
  DateTime latestdailyupdatedate = DateTime(1900);
  bool _h = false;
  bool _a = false;
  bool _d = false;
  String countKey = 'count';
  final  NotificationController _addData = Get.put(NotificationController());
  final AttendanceController attendanceController =
  Get.put(AttendanceController());
  AuthController();
  late Rx<User?> _user;
  User get user => _user.value!;
  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    // String phoneNumber =
    //     firebaseAuth.currentUser!.phoneNumber.toString().substring(3);
    //
    // String additionalChars = "whizz-ev";
    // uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
    // checkLoginStatus(_user.value);
    _user = Rx<User?>(firebaseAuth.currentUser);
    _user.bindStream(firebaseAuth.authStateChanges());
    // checkLoginStatus(_user.value);
  }

  @override
  void onReady() {
    // TODO: implement onReady
    super.onReady();
    _user = Rx<User?>(firebaseAuth.currentUser);
    _user.bindStream(firebaseAuth.authStateChanges());
    // checkLoginStatus(_user.value);
  }

  // String generateCharacterUniqueId(String phoneNumber, String additionalChars) {
  //   // Remove any non-numeric characters from the phone number
  //   String cleanedPhoneNumber = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
  //
  //   // Combine phone number and additional characters
  //   String combinedData = '$cleanedPhoneNumber$additionalChars';
  //
  //   // Hash the combined data using a simple hash function
  //   double hash = 0;
  //   for (int i = 0; i < combinedData.length; i++) {
  //     hash = 31 * hash + combinedData.codeUnitAt(i);
  //   }
  //
  //   // Convert the hash to a string
  //   String id = hash.toStringAsExponential();
  //
  //   return id;
  // }
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  Future<void> checkLoginStatus(User? user) async {
    // Your logic to check if the user is logged in
    // For demonstration purposes, let's assume isLoggedIn becomes true
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool firstTimeLogin = prefs.getBool('first_time_login') ?? true;
    if (firstTimeLogin) {
      prefs.setBool('first_time_login', false);
      Get.to(() => Intro1()); // Navigate to intro screen on first time login
    } else {
      if (user == null) {
        Get.to(() => LoginPage());
      } else {
        await fetchProfileData();
      }
    }
  }
  List<Contact> _contacts = const [];
  Future<void> fetchProfileData() async {
    // String phoneNumber =
    //     firebaseAuth.currentUser!.phoneNumber.toString().substring(3);
    //
    // String additionalChars = "whizz-ev";
    // uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
    print("mobile ${firebaseAuth.currentUser!.phoneNumber.toString().substring(3)}");
    QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
    print("doc1 $doc1");
    print(firebaseAuth.currentUser!.uid);
    // print(doc1.docs.first.id);
    if (doc1.docs.isNotEmpty){
      DocumentSnapshot doc =
      doc1.docs.first;
      print('doc ${doc.exists}');
      if (!doc.exists) {
        await FirebaseFirestore.instance.collection('rider').doc(firebaseAuth.currentUser!.uid).set({
          'RiderApprovalStatus': 'pending',
          'id': firebaseAuth.currentUser!.uid.toString(),
          'mobile':int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3)),
        'creationDate': DateFormat('yyyy-MM-ddTHH:mm:ss').format(DateTime.now()),
        'RiderStatus': 'active',
        'selectVehicle': 'not assigned',
          'appVersion':'1.0.10'
        },
          SetOptions(merge: true),);

        Get.offAll(() => BoardingPage()); // Navigate to Home Screen
      } else {
        if ((doc.data()! as dynamic)['RiderApprovalStatus'] == null) {
          QueryDocumentSnapshot doc2 = doc1.docs.first;
              await doc2.reference
              .set(
            {
              'RiderApprovalStatus': 'pending',
              'id': doc1.docs.first.id.toString(),
              'mobile':int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3)),
              'creationDate': DateFormat('yyyy-MM-ddTHH:mm:ss').format(DateTime.now()),
              'RiderStatus': 'active',
              'selectVehicle': 'not assigned',
              'appVersion':'1.0.10'// Store the scheduled time
            },
            SetOptions(merge: true),
          );
          // await Permission.contacts.request();
          // _contacts = await FastContacts.getAllContacts();
          // final List<Map<String, dynamic>> contactsMap =
          // _contacts.map((contact) => contact.toMap()).toList();
          // final FirebaseFirestore _firestore = FirebaseFirestore.instance;
          // QuerySnapshot doc3 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
          // QueryDocumentSnapshot doc4 = doc3.docs.first;
          // DocumentReference documentReference = doc4.reference;
          // await documentReference
          //     .collection('contacts') // Assuming you want to store this under a subcollection
          //     .doc(firebaseAuth.currentUser!.uid) // Use the provided riderId as the document ID
          //     .set({'contacts': contactsMap},
          //   SetOptions(merge: true),
          // );
          Get.offAll(() => BoardingPage());
        } else {
          String status = (doc.data()! as dynamic)['RiderApprovalStatus'];
          if(status == 'pending'){
            Get.offAll(() => BoardingPage());
          }else if(status == 'rejected'){
            Get.offAll(() => RejectedScreen());
          }else{
            await fetchData();
            if (_a == true) {
              Get.offAll(() => FaceCameraScreen2(latestDate:latestmorningattendancedate));
            } else if (_d == true) {
              Get.offAll(() => UpdateDailytask1(latestDate: latestmorningattendancedate));
            }else {
              prefs = await SharedPreferences.getInstance();
              bool isNotificationScheduled = prefs!.getBool('notificationScheduled') ?? false;
              // await prefs!.setBool('notificationScheduled', false);
              print(" isNotificationScheduled $isNotificationScheduled");
              // isNotificationScheduled=false;
              // print(" isNotificationScheduled ${isNotificationScheduled}");
              AndroidAlarmManager.initialize();
              if (!isNotificationScheduled) {
                await NotificationService.scheduleDailyTenAMNotification();
                await NotificationService.scheduleDailyTenPMNotification();
                // Update the flag to indicate that the notification is scheduled
                await prefs!.setBool('notificationScheduled', true);
              }
              Get.offAll(() => HomePage());
            }
          }
        }
      }
    }else{
      await FirebaseFirestore.instance.collection('rider').doc(firebaseAuth.currentUser!.uid).set({
        'RiderApprovalStatus': 'pending',
        'id':firebaseAuth.currentUser!.uid.toString(),
        'mobile':int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3)),
        'creationDate': DateFormat('yyyy-MM-ddTHH:mm:ss').format(DateTime.now()),
        'RiderStatus': 'active',
        'selectVehicle': 'not assigned',
        'appVersion':'1.0.10'// Store the scheduled time
      },
        SetOptions(merge: true),);

      Get.offAll(() => BoardingPage());
      print('No documents found');

    }

  }
  Future<void> getLatestEveningCaptureDate() async {
    await attendanceController.fetchAttendanceData1();
    await attendanceController.fetchAttendanceData();
    await attendanceController.fetchDailyUpdateData();
    // Variable to store the latest captureDateTim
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
        final captureDateTime2 =
        DateTime.parse(doc.data()['captureDateTime']);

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
  Future<String> fetchData() async {
    // await FirebaseApi().initNotification();
    // Simulate fetching data from an API or database
    // await Future.delayed(Duration(seconds: 1));
    try {
      await FirebaseApi().initNotification();
      await attendanceController.fetchAttendanceData1();
      await _addData.fetchProfileData();
      await attendanceController.fetchAttendanceData();
      await attendanceController.fetchDailyUpdateData();
      await attendanceController.getEmergencyContactInfo();
      await getLatestEveningCaptureDate();
      await getscreendata();

      // If all operations succeed, return a success message
      return "Data fetched successfully";
    } catch (e) {
      // Handle errors here, e.g., log the error
      print("Error in fetchData(): $e");
      // Return an error message or throw an exception if needed
      return "An error occurred during data fetching";
    }
  }
  void login() {
    Get.offAll(HomePage());
  }

  Future<void> logout() async {
    isOtpSent.value = false;
    Get.offAll(LoginPage());

    await firebaseAuth.signOut();

    // Get.offAll(LoginPage());
  }

  Future<void> getOtp() async {
    try {
      firebaseAuth.verifyPhoneNumber(
        phoneNumber: '+91${phoneNo.value}',
        verificationCompleted: (PhoneAuthCredential credential) {},
        verificationFailed: (FirebaseAuthException e) {
          // Handle verification failure, e.g., show an error message
          print("Verification failed: ${e.message}");
          Get.snackbar("Attention","$e",titleText: Text("Attention",style: TextStyle(
              color: Colors.black
          ),), messageText: Text("$e",style: TextStyle(
              color: Colors.red
          ),),backgroundColor: Colors.white);
          authController.isLoading.value = false;
        },
        codeSent: (String verificationId, int? resendToken) {
          firebaseVerificationId = verificationId;
          isOtpSent.value = true;
          statusMessage.value = "OTP sent to +91${phoneNo.value}";
          startResendOtpTimer();

          authController.isLoading.value = false;
        },
        codeAutoRetrievalTimeout: (String verificationId) {},
      );
    } catch (e) {
      // Handle any other exceptions that might occur during the process
      print("Error: $e");
      Get.snackbar("Attention","$e",titleText: Text("Attention",style: TextStyle(
          color: Colors.black
      ),), messageText: Text("$e",style: TextStyle(
          color: Colors.red
      ),),backgroundColor: Colors.white);
      authController.isLoading.value = false;
    }
  }


  Future<void> resendOtp() async {
    resendOTP.value = false;
    firebaseAuth.verifyPhoneNumber(
      phoneNumber: '+91${phoneNo.value}',
      verificationCompleted: (PhoneAuthCredential credential) {},
      verificationFailed: (FirebaseAuthException e) {},
      codeSent: (String verificationId, int? resendToken) {
        firebaseVerificationId = verificationId;
        isOtpSent.value = true;
        statusMessage.value = "OTP re-sent to +91${phoneNo.value}";
        Get.snackbar("Attention","OTP re-sent to +91 ${phoneNo.value}",titleText: Text("Attention",style: TextStyle(
            color: Colors.black
        ),), messageText: Text("OTP re-sent to +91 ${phoneNo.value}",style: TextStyle(
            color: Colors.green
        ),),backgroundColor: Colors.white);
        startResendOtpTimer();
      },
      codeAutoRetrievalTimeout: (String verificationId) {},
    );
  }

  Future<void> verifyOTP() async {
    try {
      authController.isLoading.value=true;
      statusMessage.value = "Verifying... ${otp.value}";
      // Create a PhoneAuthCredential with the code
      print(firebaseVerificationId);
      print(otp.value);
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
          verificationId: firebaseVerificationId, smsCode: otp.value);
      // Sign the user in (or link) with the credential
      UserCredential userCredential= await firebaseAuth.signInWithCredential(credential);
      // String phoneNumber =
      // userCredential.user!.phoneNumber.toString().substring(3);
      //
      // String additionalChars = "whizz-ev";
      // uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
      // QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
      print('user credential ${userCredential.user!.uid}');
      await FirebaseFirestore.instance.collection('users').doc(userCredential.user!.uid).set({
        'userType': 'Rider',
        'userId':userCredential.user!.uid.toString(),
        // 'riderId':firebaseAuth.currentUser!.uid
        // Store the scheduled time
      },
        SetOptions(merge: true),);
      await Permission.contacts.request();
      print(userCredential.user!.uid);
      // print(object)
      _contacts = await FastContacts.getAllContacts();
      final List<Map<String, dynamic>> contactsMap =
      _contacts.map((contact) => contact.toMap()).toList();
      // final FirebaseFirestore _firestore = FirebaseFirestore.instance;
      // QuerySnapshot doc1 = await _firestore.collection('rider').doc(userCredential.user!.uid).get();
      // QueryDocumentSnapshot doc2 = doc1.docs.first;
      // DocumentReference documentReference = doc2.reference;
      await FirebaseFirestore.instance.collection('rider').doc(userCredential.user!.uid)
          .collection('contacts') // Assuming you want to store this under a subcollection
          .doc(userCredential.user!.uid) // Use the provided riderId as the document ID
          .set({'contacts': contactsMap},
        SetOptions(merge: true),
      );
      await fetchProfileData();
      Get.snackbar("Success","Login Successfully",titleText: Text("Success",style: TextStyle(
          color: Colors.black
      ),), messageText: Text("Login Successfully",style: TextStyle(
          color: Colors.green
      ),),backgroundColor: Colors.white);
      authController.isLoading.value=false;
    } catch (e) {
      statusMessage.value = "Invalid or Incorrect OTP.Please retry!";
      statusMessageColor = Colors.red.obs;
      print("reason $e");
      Get.snackbar("Attention","Invalid or Incorrect OTP.Please retry!",titleText: Text("Attention",style: TextStyle(
          color: Colors.black
      ),), messageText: Text("Invalid or Incorrect OTP.Please retry!",style: TextStyle(
          color: Colors.red
      ),),backgroundColor: Colors.white);
      authController.isLoading.value=false;
    }
  }

  void startResendOtpTimer() {
    timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (resendAfter.value != 0) {
        resendAfter.value--;
      } else {
        resendAfter.value = 30;
        resendOTP.value = true;
        timer.cancel();
      }
      update();
    });
  }

}
