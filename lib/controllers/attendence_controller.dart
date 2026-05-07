import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:whizz_ev/constants.dart';
import 'package:whizz_ev/model/dailyUpdatemodel.dart';

class AttendanceController extends GetxController {

  Rx<String?> emergencyContact= Rx<String?>(null);
  // ...
  Rx<File?> capturedImage = Rx<File?>(null);
  RxList<QueryDocumentSnapshot<Map<String, dynamic>>> attendanceData =
  RxList<QueryDocumentSnapshot<Map<String, dynamic>>>();
  Rx<File?> capturedImage1 = Rx<File?>(null);
  RxList<QueryDocumentSnapshot<Map<String, dynamic>>> attendanceData1 =
  RxList<QueryDocumentSnapshot<Map<String, dynamic>>>();
  RxList<QueryDocumentSnapshot<Map<String, dynamic>>> dailyUpdateData =
  RxList<QueryDocumentSnapshot<Map<String, dynamic>>>();
  // String uniqueId="";
  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    // String phoneNumber = firebaseAuth.currentUser!.phoneNumber.toString().substring(3);
    // print(phoneNumber);
    // String additionalChars = "whizz-ev";
    // uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
    // print(uniqueId);
    fetchAttendanceData();
    fetchAttendanceData1();
    fetchDailyUpdateData();
  }

  void captureImage(File? image) {
    capturedImage.value = image;
  }
  void captureImage1(File? image) {
    capturedImage1.value = image;
  }

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  // String generateCharacterUniqueId(String phoneNumber, String additionalChars) {
  //   // Remove any non-numeric characters from the phone number
  //   String cleanedPhoneNumber = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
  //
  //
  //
  //   // Combine phone number and additional characters
  //   String combinedData = '$cleanedPhoneNumber$additionalChars';
  //
  //
  //
  //   // Hash the combined data using a simple hash function
  //   double hash = 0;
  //   for (int i = 0; i < combinedData.length; i++) {
  //     hash = 31 * hash + combinedData.codeUnitAt(i);
  //   }
  //
  //
  //
  //   // Convert the hash to a string
  //   String id = hash.toStringAsExponential();
  //
  //
  //
  //   return id;
  // }

  Future<void> uploadAndStoreImage(File image,String url) async {
    // String phoneNumber = firebaseAuth.currentUser!.phoneNumber.toString().substring(3);
    // print(phoneNumber);
    // String additionalChars = "whizz-ev";
    // uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
    QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
    QueryDocumentSnapshot doc2 = doc1.docs.first;
    DocumentReference documentReference = doc2.reference;

    CollectionReference collectionReference= documentReference
        .collection('morningAttendance');
    // Store image info in Firestore
    try {
      await collectionReference
          .add({
        'link': url,
        'captureDateTime': DateTime.now().toString(),
        'timestamp': FieldValue.serverTimestamp(),
      });
    }catch(e){
      print(e.toString());
    }

    capturedImage.value = image;
  }
  Future<void> fetchAttendanceData() async /**/{
    // String phoneNumber = firebaseAuth.currentUser!.phoneNumber.toString().substring(3);
    // print(phoneNumber);
    // String additionalChars = "whizz-ev";
    // uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
try{
  QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
  QueryDocumentSnapshot doc2 = doc1.docs.first;
  DocumentReference documentReference = doc2.reference;
  final querySnapshot = await documentReference.collection('morningAttendance').get();
  attendanceData.assignAll(querySnapshot.docs);
}catch(e){

}
    // ... your existing logic
  }
  Future<void> uploadAndStoreImage1(File image,String url) async {
    // String phoneNumber = firebaseAuth.currentUser!.phoneNumber.toString().substring(3);
    // print(phoneNumber);
    // String additionalChars = "whizz-ev";
    // uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
    // Store image info in Firestore
    final formattedDateTime = DateFormat("yyyy-MM-dd").format(DateTime.now());
    QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
    QueryDocumentSnapshot doc2 = doc1.docs.first;
    DocumentReference documentReference = doc2.reference;
    await documentReference.collection('eveningAttendance').add({
      'link': url,
      'captureDateTime': formattedDateTime.toString(),
      'timestamp': FieldValue.serverTimestamp(),
    });

    capturedImage1.value = image;

  }
  Future<void> uploadAndStoreImage2(String date,File image,String url) async {
    // String phoneNumber = firebaseAuth.currentUser!.phoneNumber.toString().substring(3);
    // print(phoneNumber);
    // String additionalChars = "whizz-ev";
    // uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
    // Store image info in Firestore
    QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
    QueryDocumentSnapshot doc2 = doc1.docs.first;
    DocumentReference documentReference = doc2.reference;
    await documentReference.collection('eveningAttendance').add({
      'link': url,
      'captureDateTime': date,
      'timestamp': FieldValue.serverTimestamp(),
    });

    capturedImage1.value = image;

  }
  Future<void> fetchAttendanceData1() async {
    // String phoneNumber = firebaseAuth.currentUser!.phoneNumber.toString().substring(3);
    // print(phoneNumber);
    // String additionalChars = "whizz-ev";
    // uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
    QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
    QueryDocumentSnapshot doc2 = doc1.docs.first;
    DocumentReference documentReference = doc2.reference;
    try {
      final querySnapshot = await documentReference
          .collection('eveningAttendance')
          .get();
      attendanceData1.assignAll(querySnapshot.docs);
    }catch(e){

    }
    // ... your existing logic
  }
  Future<void> uploadDailyUpdate(String orderRecieved,String orderDelivered,String orderCanceled,String orderPickup,String orderCash) async {
    // String phoneNumber = firebaseAuth.currentUser!.phoneNumber.toString().substring(3);
    // print(phoneNumber);
    // String additionalChars = "whizz-ev";
    // uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
    // Store image info in Firestore
    final formattedDateTime = DateFormat("yyyy-MM-dd").format(DateTime.now());
    QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
    QueryDocumentSnapshot doc2 = doc1.docs.first;
    DocumentReference documentReference = doc2.reference;
    await documentReference.collection('dailyUpdate').add({
      'orderRecieved': orderRecieved,
      'orderDelivered':orderDelivered,
      'orderCanceled':orderCanceled,
      'orderPickup':orderPickup,
      'orderCash':orderCash,
      'captureDateTime': formattedDateTime.toString(),
      'timestamp': FieldValue.serverTimestamp(),
    });


  }
  Future<void> fetchDailyUpdateData() async {
    // String phoneNumber = firebaseAuth.currentUser!.phoneNumber.toString().substring(3);
    // print(phoneNumber);
    // String additionalChars = "whizz-ev";
    // uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
    QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
    QueryDocumentSnapshot doc2 = doc1.docs.first;
    DocumentReference documentReference = doc2.reference;
    try {
      final querySnapshot = await documentReference
          .collection('dailyUpdate')
          .get();
      dailyUpdateData.assignAll(querySnapshot.docs);
    }catch(e){

    }
    // ... your existing logic
  }
  Future<void> uploadDailyUpdate1(String date, String orderRecieved,String orderDelivered,String orderCanceled,String orderPickup,String orderCash) async {
    // String phoneNumber = firebaseAuth.currentUser!.phoneNumber.toString().substring(3);
    // print(phoneNumber);
    // String additionalChars = "whizz-ev";
    // uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
    // Store image info in Firestore
    QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
    QueryDocumentSnapshot doc2 = doc1.docs.first;
    DocumentReference documentReference = doc2.reference;
    await documentReference.collection('dailyUpdate').add({
      'orderRecieved': orderRecieved,
      'orderDelivered':orderDelivered,
      'orderCanceled':orderCanceled,
      'orderPickup':orderPickup,
      'orderCash':orderCash,
      'captureDateTime': date,
      'timestamp': FieldValue.serverTimestamp(),
    });


  }
// ...
  Future<List<DailyUpdateModel>> fetchDailyUpdateDataForDate(DateTime date) async {
    // String phoneNumber = firebaseAuth.currentUser!.phoneNumber.toString().substring(3);
    // print(phoneNumber);
    // String additionalChars = "whizz-ev";
    // uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
    QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
    QueryDocumentSnapshot doc2 = doc1.docs.first;
    DocumentReference documentReference = doc2.reference;
    final formattedDate = DateFormat("yyyy-MM-dd").format(date).toString();
    print(formattedDate);// Format date as needed
    final querySnapshot = await documentReference
        .collection('dailyUpdate')
        .where('captureDateTime', isEqualTo: formattedDate)
        .get();

    // Process the fetched data as needed and return it
    final dailyUpdateDataForDate = querySnapshot.docs.map((doc) {
      // Parse the document data and return it as an object
      // You can define a model class for daily updates and use it here
      return DailyUpdateModel(
        orderReceived: doc['orderRecieved'],
        orderDelivered: doc['orderDelivered'],
        orderCanceled: doc['orderCanceled'],
        orderPickup: doc['orderPickup'],
        orderCash: doc['orderCash'],
        captureDateTime:doc['captureDateTime'],
        // Add other fields here
      );
    }).toList();

    return dailyUpdateDataForDate;
  }

  Future<void> getEmergencyContactInfo() async {
    try {
      QuerySnapshot snapshot = await firestore
          .collection('emergencyContactNo')
          .get();

      if (snapshot.docs.isNotEmpty) {
        // If there are documents in the collection, get the first one
        DocumentSnapshot doc = snapshot.docs.first;
        print(doc);
        emergencyContact.value=(doc.data()! as dynamic)['mobileNo'];
        print(emergencyContact.value);
      } else {
        // If no documents are found, return null or handle as needed
        return;
      }
    } catch (e) {
      // Get.snackbar('Error getting Info', e.toString());
      return;
    }
  }
}
