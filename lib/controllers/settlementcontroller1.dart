import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:whizz_ev/constants.dart';

class SettlementController1 extends GetxController {
  RxList<QueryDocumentSnapshot> collectionData1 = <QueryDocumentSnapshot>[].obs;
  bool isLoading = false;
  bool hasMoreData = true;

  // Variables to manage pagination
  int pageSize = 10;
  DocumentSnapshot? lastDocument;
  void resetPagination() {
    lastDocument = null;
  }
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

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  Future<void> fetchAllCollection() async {
    // String phoneNumber = firebaseAuth.currentUser!.phoneNumber.toString().substring(3);
    //
    // String additionalChars = "whizz-ev";
    // var uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
    if (isLoading || !hasMoreData) return;

    isLoading = true;

    try {
      QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
      QueryDocumentSnapshot doc2 = doc1.docs.first;
      DocumentReference documentReference = doc2.reference;
      Query query = documentReference
          .collection('settlements')
          .orderBy('timestamp', descending: true)
          .limit(pageSize);

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument!);
      }

      final QuerySnapshot querySnapshot = await query.get();

      if (querySnapshot.docs.isNotEmpty) {
        lastDocument = querySnapshot.docs.last;
        collectionData1.addAll(querySnapshot.docs);
      } else {
        // No more data available
        hasMoreData = false;
      }
    } catch (e) {
      print('Error fetching data: $e');
    } finally {
      isLoading = false;
    }
  }
}
