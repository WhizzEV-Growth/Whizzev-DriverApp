import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart' as firestore;
import 'package:get/get.dart';
import 'package:whizz_ev/constants.dart';

class NotificationController extends GetxController {
  RxList<firestore.QueryDocumentSnapshot> notifications = <firestore.QueryDocumentSnapshot>[].obs;
  Rx<String?> name = Rx<String?>(null);
  Rx<String?> profilepic = Rx<String?>(null);
  // String uniqueId="";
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
  Future<void> fetchNotifications() async {
    firestore.QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
    firestore.QueryDocumentSnapshot doc2 = doc1.docs.first;
    firestore.DocumentReference documentReference = doc2.reference;
    try {
      final snapshot = await documentReference.collection('notifications')
          .orderBy('timestamp',
      descending: true)
          .get();
      notifications.assignAll(snapshot.docs);
    } catch (e) {
      print('Error fetching notifications: $e');
    }
  }
  Future<void> storedata(String link,String name) async {
    // String phoneNumber = firebaseAuth.currentUser!.phoneNumber.toString().substring(3);
    //
    // String additionalChars = "whizz-ev";
    // uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
    firestore.QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
    firestore.QueryDocumentSnapshot doc2 = doc1.docs.first;
    firestore.DocumentReference documentReference = doc2.reference;
    await documentReference.update({
      'profilepic': link,
      'profilename': name, // Store the scheduled time

    });
  }
  Future<void> storeToken(String token) async {
    // String phoneNumber = firebaseAuth.currentUser!.phoneNumber.toString().substring(3);
    //
    // String additionalChars = "whizz-ev";
    // uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
    firestore.QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
    firestore.QueryDocumentSnapshot doc2 = doc1.docs.first;
    firestore.DocumentReference documentReference = doc2.reference;
    await documentReference.update({
      'Token': token,
      'appVersion':'1.0.10'
// Store the scheduled time

    });
  }
  final firestore.FirebaseFirestore _firestore = firestore.FirebaseFirestore.instance;
  Future<void> fetchProfileData() async {
    // String phoneNumber = firebaseAuth.currentUser!.phoneNumber.toString().substring(3);
    //
    // String additionalChars = "whizz-ev";
    // uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
    firestore.QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
    firestore.QueryDocumentSnapshot doc2 = doc1.docs.first;
    firestore.DocumentReference documentReference = doc2.reference;
    firestore.DocumentSnapshot doc = await documentReference.get();
    name.value=(doc.data()! as dynamic)['profilename'];
    print("pankaj");
    String? key=(doc.data()! as dynamic)['profilepic'];
    print('key $key');

    if (key != null) {
      print('key $key');

      final result1 = await Amplify.Storage.getUrl(path: StoragePath.fromString(key)).result;
      final url = result1.url.toString();
      print(url);
      profilepic.value = url;
        } else {
      // Handle the case when key is null
      print('Error: key is null');
    }
    // ... your existing logic
  }


}
