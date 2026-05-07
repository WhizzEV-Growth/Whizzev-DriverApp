

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:whizz_ev/constants.dart';
import 'package:whizz_ev/model/drivingLicence.dart';
import 'package:whizz_ev/model/onBoarding.dart';
import 'package:whizz_ev/model/panCard.dart';
import 'package:whizz_ev/model/riderAadhar.dart';
import 'package:whizz_ev/model/riderAddress.dart';
import 'package:whizz_ev/model/riderBank.dart';
import 'package:whizz_ev/model/riderBasicDetails.dart';

class DataController extends GetxController {
  // String uniqueId="";
  RxMap<String, String> hubMap=RxMap<String, String>({});
  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
  }

  Future<List<String>> getAllBrandNames() async {
    QuerySnapshot querySnapshot =
    await FirebaseFirestore.instance.collection('brandDetails').get();

    List<String> colleges = querySnapshot.docs
        .map((doc) => (doc.data()! as dynamic)['brandName'] as String)
        .toList();
    return colleges;

  }
  Future<List<String>> getAllVendorNames() async {
    QuerySnapshot querySnapshot =
    await FirebaseFirestore.instance.collection('vendorDetails').get();

    List<String> colleges = querySnapshot.docs
        .map((doc) => (doc.data()! as dynamic)['vendorName'] as String)
        .toList();
    return colleges;

  }
  Future<List<String>> getAllHubNames() async {
    QuerySnapshot querySnapshot =
    await FirebaseFirestore.instance.collection('hubss').get();

    List<String> colleges = querySnapshot.docs
        .map((doc) => (doc.data()! as dynamic)['hubName'] as String)
        .toList();
    hubMap.value = { for (var doc in querySnapshot.docs) (doc.data()! as dynamic)['hubName'] as String : (doc.data()! as dynamic)['hubUid'] as String };
    return colleges;

  }
  Future<List<String>> getAllStoreNames(String brandName) async {
    QuerySnapshot querySnapshot =
    await FirebaseFirestore.instance.collection('stores').where('brand', isEqualTo:brandName).get();

    List<String> colleges = querySnapshot.docs
        .map((doc) => (doc.data()! as dynamic)['name'] as String)
        .toList();
    return colleges;

  }
  Future<List<String>> getAllTeamLeaderNames() async {
    QuerySnapshot querySnapshot =
    await FirebaseFirestore.instance.collection('users').where('userType', isEqualTo: 'TeamLeader').get();

    List<String> colleges = querySnapshot.docs
        .map((doc) => (doc.data()! as dynamic)['name'] as String)
        .toList();
    print(colleges);
    return colleges;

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
  Future<void> uploadBoardingInfo(
      String firstName,
      String lastName,
      String email,
      String brandName,
      String hubName,
      String storesName,
      String teamLeaderName,
      String city,
      ) async {
    try {
      // String phoneNumber = firebaseAuth.currentUser!.phoneNumber.toString().substring(3);
      //
      // String additionalChars = "whizz-ev";

      // uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
      QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
      QueryDocumentSnapshot doc2 = doc1.docs.first;
      DocumentReference documentReference = doc2.reference;
     OnBoardingModel onBoardingModel=OnBoardingModel(
       id: doc2.id,
         firstname: firstName,
         lastname: lastName, email: email, brand: brandName, hub: hubName, store: storesName, teamLeader: teamLeaderName, creationDate: DateFormat('yyyy-MM-ddTHH:mm:ss.SSSZ').format(DateTime.now()), city: city, mapMarker: './assets/images/scooter.png', RiderStatus: 'active', selectVehicle:'not assigned');

      await documentReference
          .set(
        onBoardingModel.toJson(),
        SetOptions(merge: true)
      );
    } catch (e) {
      // Get.snackbar('Error uploading Info', e.toString());
    }
  }
  Future<OnBoardingModel?> getFirstOnBoardingInfo() async {
    // String phoneNumber = firebaseAuth.currentUser!.phoneNumber.toString().substring(3);
    //
    // String additionalChars = "whizz-ev";
    // uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
    // print(uniqueId);
    try {
      QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
      QueryDocumentSnapshot doc2 = doc1.docs.first;
      DocumentReference documentReference = doc2.reference;
      print(doc2.id);
      // DocumentReference documentReference =
      // firestore.collection('rider').doc(uniqueId);
      DocumentSnapshot docSnapshot = await documentReference.get();

      if (docSnapshot.exists) {
        // If there are documents in the collection, get the first one
        Map<String, dynamic> data = docSnapshot.data() as Map<String, dynamic>;
        // Use 'as' for casting
        print(data);
        print(data);
        return OnBoardingModel.fromJson(data);



      } else {
        print("Pankaj");
        // If no documents are found, return null or handle as needed
        return null;
      }
    } catch (e) {
      // Get.snackbar('Error getting Info', e.toString());
      print('Error getting Info ${e.toString()}');
      return null;
    }
  }

  Future<void> uploadRidersBasicDetails(
      String dob,
      String gender,
      String fatherName,
      String nationality,
      int emergencyContact,
      int alternateNumber,
      String alternativeContactNumber,
      ) async {
    try {
      // String phoneNumber = firebaseAuth.currentUser!.phoneNumber.toString().substring(3);
      //
      // String additionalChars = "whizz-ev";
      // uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
      // Create a RidersBasicDetailsModel instance
      QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
      QueryDocumentSnapshot doc2 = doc1.docs.first;
      DocumentReference documentReference = doc2.reference;
      RidersBasicDetailsModel ridersBasicDetails = RidersBasicDetailsModel(
        dob: dob,
        gender: gender,
        fatherName: fatherName,
        nationality: nationality,
        emergencyContact: emergencyContact,
        alternateNumber: alternateNumber,
        alternativeContactNumber: alternativeContactNumber,
        riderId:doc2.id,
      );

      // Upload the data to Firestore
      await documentReference.collection('ridersBasicDetails').doc(doc2.id) // Use the user's UID as the document ID
          .set(
        ridersBasicDetails.toJson(),
        SetOptions(merge: true),
      );

      // Display a success message or handle further actions as needed
    } catch (e) {
      // Handle any errors that occur during the upload
      Get.snackbar('Error uploading Riders Basic Details', e.toString());
    }
  }
  Future<RidersBasicDetailsModel?> getFirstRiderBasicDetailsInfo() async {
    // String phoneNumber = firebaseAuth.currentUser!.phoneNumber.toString().substring(3);
    //
    // String additionalChars = "whizz-ev";
    // uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
    try {
      QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
      QueryDocumentSnapshot doc2 = doc1.docs.first;
      DocumentReference documentReference = doc2.reference;
      CollectionReference collectionReference =
      documentReference.collection('ridersBasicDetails');
      QuerySnapshot querySnapshot = await collectionReference.get();
      DocumentSnapshot docSnapshot = querySnapshot.docs.first;

      if (docSnapshot.exists) {
        // If there are documents in the collection, get the first one
        Map<String, dynamic> data = docSnapshot.data() as Map<String, dynamic>;
        // Use 'as' for casting
        print('data $data');
        return RidersBasicDetailsModel.fromJson(data);

      } else {
        // If no documents are found, return null or handle as needed
        return null;
      }
    } catch (e) {
      // Get.snackbar('Error getting Info', e.toString());
      return null;
    }
  }
  Future<void> uploadPancardDetails(
      String pancardname,
      String pancardnumber,
      String pancarddob,
      String pancardimage,
      String pancardStatus,
      ) async {
    try {
      // Assuming you have authentication and Firestore instances set up

      // Get the current user's UID
      // String phoneNumber = firebaseAuth.currentUser!.phoneNumber.toString().substring(3);
      //
      // String additionalChars = "whizz-ev";
      // uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);

      QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
      QueryDocumentSnapshot doc2 = doc1.docs.first;
      DocumentReference documentReference = doc2.reference;
      // Create a PanCardDetailsModel instance
      PanCardDetailsModel panCardDetails = PanCardDetailsModel(
        pancardname: pancardname,
        pancardnumber: pancardnumber,
        pancarddob: pancarddob,
        riderId: doc2.id,
        pancardimage: pancardimage, pancardStatus: pancardStatus,
      );

      // Upload the data to Firestore
      await documentReference
          .collection('riderPanCard') // Assuming you want to store this under a subcollection
          .doc(doc2.id) // Use the provided riderId as the document ID
          .set(
        panCardDetails.toJson(),
        SetOptions(merge: true),
      );

      // Display a success message or handle further actions as needed
    } catch (e) {
      // Handle any errors that occur during the upload
      Get.snackbar('Error uploading Pancard Details', e.toString());
    }
  }
  Future<PanCardDetailsModel?> getPanCardDetailsInfo() async {
    // String phoneNumber = firebaseAuth.currentUser!.phoneNumber.toString().substring(3);
    //
    // String additionalChars = "whizz-ev";
    // uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
    try {
      QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
      QueryDocumentSnapshot doc2 = doc1.docs.first;
      DocumentReference documentReference = doc2.reference;
      CollectionReference collectionReference =
      documentReference.collection('riderPanCard');
      QuerySnapshot querySnapshot= await collectionReference.get();
      DocumentSnapshot docSnapshot = querySnapshot.docs.first;

      if (docSnapshot.exists) {
        // If there are documents in the collection, get the first one
        Map<String, dynamic> data = docSnapshot.data() as Map<String, dynamic>; // Use 'as' for casting
        return PanCardDetailsModel.fromJson(data);

      } else {
        // If no documents are found, return null or handle as needed
        return null;
      }
    } catch (e) {
      // Get.snackbar('Error getting Info', e.toString());
      return null;
    }
  }
  Future<void> uploadDrivingLicenseDetails(
      String drivinglicensename,
      String drivinglicensenum,
      String drivinglicensedob,
      String drivingexpire,
      String drivinglicenseimage,
      String drivinglicenceStatus,
      ) async {
    try {
      // Assuming you have authentication and Firestore instances set up

      // Get the current user's UID
      // String phoneNumber = firebaseAuth.currentUser!.phoneNumber.toString().substring(3);
      //
      // String additionalChars = "whizz-ev";
      // uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
      QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
      QueryDocumentSnapshot doc2 = doc1.docs.first;
      DocumentReference documentReference = doc2.reference;
      // Create a DrivingLicenseDetailsModel instance
      DrivingLicenseDetailsModel drivingLicenseDetails = DrivingLicenseDetailsModel(
        drivinglicensename: drivinglicensename,
        drivinglicensenum: drivinglicensenum,
        drivinglicensedob: drivinglicensedob,
        drivingexpire: drivingexpire,
        riderId: doc2.id,
        drivinglicenseimage: drivinglicenseimage, drivinglicenceStatus: drivinglicenceStatus,
      );

      // Upload the data to Firestore
      await documentReference
          .collection('riderDrivingLicense') // Assuming you want to store this under a subcollection
          .doc(doc2.id) // Use the provided riderId as the document ID
          .set(
        drivingLicenseDetails.toJson(),
        SetOptions(merge: true),
      );

      // Display a success message or handle further actions as needed
    } catch (e) {
      // Handle any errors that occur during the upload
      Get.snackbar('Error uploading Driving License Details', e.toString());
    }
  }
  Future<DrivingLicenseDetailsModel?> getDrivingDetailsInfo() async {
    // String phoneNumber = firebaseAuth.currentUser!.phoneNumber.toString().substring(3);
    //
    // String additionalChars = "whizz-ev";
    // uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
    try {
      QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
      QueryDocumentSnapshot doc2 = doc1.docs.first;
      DocumentReference documentReference = doc2.reference;
      CollectionReference collectionReference =
      documentReference.collection('riderDrivingLicense');
      QuerySnapshot querySnapshot = await collectionReference.get();
      DocumentSnapshot docSnapshot = querySnapshot.docs.first;

      if (docSnapshot.exists) {
        // If there are documents in the collection, get the first one
        Map<String, dynamic> data = docSnapshot.data() as Map<String, dynamic>; // Use 'as' for casting
        return DrivingLicenseDetailsModel.fromJson(data);

      } else {
        // If no documents are found, return null or handle as needed
        return null;
      }
    } catch (e) {
      // Get.snackbar('Error getting Info', e.toString());
      return null;
    }
  }
  Future<void> uploadAadharCardDetails(
      String idcardname,
      int externalid,
      String aadhardob,
      String aadharcardimage,
      String aadharcardStatus,
      ) async {
    try {
      // Assuming you have authentication and Firestore instances set up

      // Get the current user's UID
      // String phoneNumber = firebaseAuth.currentUser!.phoneNumber.toString().substring(3);
      //
      // String additionalChars = "whizz-ev";
      // uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
      QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
      QueryDocumentSnapshot doc2 = doc1.docs.first;
      DocumentReference documentReference = doc2.reference;
      // Create an AadharCardDetailsModel instance
      AadharCardDetailsModel aadharCardDetails = AadharCardDetailsModel(
        idcardname: idcardname,
        externalid: externalid,
        aadhardob: aadhardob,
        riderId: doc2.id,
        aadharcardimage: aadharcardimage, aadharcardStatus: aadharcardStatus,
      );

      // Upload the data to Firestore
      await documentReference
          .collection('riderAadhar') // Assuming you want to store this under a subcollection
          .doc(doc2.id) // Use the provided riderId as the document ID
          .set(
        aadharCardDetails.toJson(),
        SetOptions(merge: true),
      );

      // Display a success message or handle further actions as needed
    } catch (e) {
      // Handle any errors that occur during the upload
      Get.snackbar('Error uploading Aadhar Card Details', e.toString());
    }
  }
  Future<AadharCardDetailsModel?> getAadharDetailsInfo() async {
    // String phoneNumber = firebaseAuth.currentUser!.phoneNumber.toString().substring(3);
    //
    // String additionalChars = "whizz-ev";
    // uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
    try {
      QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
      QueryDocumentSnapshot doc2 = doc1.docs.first;
      DocumentReference documentReference = doc2.reference;
      CollectionReference collectionReference =
     documentReference.collection('riderAadhar');
      QuerySnapshot querySnapshot=await collectionReference.get();
      DocumentSnapshot docSnapshot = querySnapshot.docs.first;

      if (docSnapshot.exists) {
        // If there are documents in the collection, get the first one
        Map<String, dynamic> data = docSnapshot.data() as Map<String, dynamic>; // Use 'as' for casting
        return AadharCardDetailsModel.fromJson(data);

      } else {
        // If no documents are found, return null or handle as needed
        return null;
      }
    } catch (e) {
      // Get.snackbar('Error getting Info', e.toString());
      return null;
    }
  }
  Future<void> uploadRidersAddressDetails(
      String currentaddline1,
      String currentaddline2,
      String? googleaddress,
      String street,
      String city,
      String state,
      String landmark,
      int pincode,
      bool sameAsCurrent,
      String permanentaddline1,
      String permanentaddline2,
      String googleaddress2,
      String street1,
      String city1,
      String state1,
      String landmark1,
      int pincode1,
      ) async {
    try {
      // Assuming you have authentication and Firestore instances set up

      // Get the current user's UID
      // String phoneNumber = firebaseAuth.currentUser!.phoneNumber.toString().substring(3);
      //
      // String additionalChars = "whizz-ev";
      // uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
      QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
      QueryDocumentSnapshot doc2 = doc1.docs.first;
      DocumentReference documentReference = doc2.reference;

      // Create a RidersAddressModel instance
      RidersAddressModel ridersAddressDetails = RidersAddressModel(
        currentaddline1: currentaddline1,
        currentaddline2: currentaddline2,
        googleaddress: googleaddress,
        street: street,
        city: city,
        state: state,
        landmark: landmark,
        pincode: pincode,
        sameAsCurrent: sameAsCurrent,
        permanentaddline1: permanentaddline1,
        permanentaddline2: permanentaddline2,
        googleaddress2: googleaddress2,
        street1: street1,
        city1: city1,
        state1: state1,
        landmark1: landmark1,
        pincode1: pincode1,
        riderId: doc2.id,
      );

      // Upload the data to Firestore
      await documentReference
          .collection('riderAdderss') // Assuming you want to store this under a subcollection
          .doc(doc2.id) // Use the provided riderId as the document ID
          .set(
        ridersAddressDetails.toJson(),
        SetOptions(merge: true),
      );

      // Display a success message or handle further actions as needed
    } catch (e) {
      // Handle any errors that occur during the upload
      Get.snackbar('Error uploading Riders Address Details', e.toString());
    }
  }
  Future<RidersAddressModel?> getRiderAddressInfo() async {
    // String phoneNumber = firebaseAuth.currentUser!.phoneNumber.toString().substring(3);
    //
    // String additionalChars = "whizz-ev";
    // uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
    try {
      QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
      QueryDocumentSnapshot doc2 = doc1.docs.first;
      DocumentReference documentReference = doc2.reference;
      CollectionReference collectionReference =
      documentReference.collection('riderAdderss');
      QuerySnapshot querySnapshot=await collectionReference.get();
      DocumentSnapshot docSnapshot = querySnapshot.docs.first;

      if (docSnapshot.exists) {
        // If there are documents in the collection, get the first one
        Map<String, dynamic> data = docSnapshot.data() as Map<String, dynamic>;
        print(data);
        print(RidersAddressModel.fromJson(data));// Use 'as' for casting
        return RidersAddressModel.fromJson(data);

      } else {
        // If no documents are found, return null or handle as needed
        return null;
      }
    } catch (e) {
      // Get.snackbar('Error getting Info', e.toString());
      return null;
    }
  }
  Future<void> uploadRidersBankDetails(
      String accountholdername,
      int accountnumber,
      String bankname,
      String ifsccode,
      String bankbranchname,
      String bankProof,
      String bankverifyStatus,
      ) async {
    try {
      // Assuming you have authentication and Firestore instances set up

      // Get the current user's UID
      // String phoneNumber = firebaseAuth.currentUser!.phoneNumber.toString().substring(3);
      //
      // String additionalChars = "whizz-ev";
      // uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
      QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
      QueryDocumentSnapshot doc2 = doc1.docs.first;
      DocumentReference documentReference = doc2.reference;

      // Create a RidersBankDetailsModel instance
      RidersBankDetailsModel ridersBankDetails = RidersBankDetailsModel(
        accountholdername: accountholdername,
        accountnumber: accountnumber,
        bankname: bankname,
        ifsccode: ifsccode,
        bankbranchname: bankbranchname,
        riderId: doc2.id,
        bankProof: bankProof, bankverifyStatus: bankverifyStatus,
      );

      // Upload the data to Firestore
      await documentReference
          .collection('riderBankDetails') // Assuming you want to store this under a subcollection
          .doc(doc2.id) // Use the provided riderId as the document ID
          .set(
        ridersBankDetails.toJson(),
        SetOptions(merge: true),
      );

      // Display a success message or handle further actions as needed
    } catch (e) {
      // Handle any errors that occur during the upload
      Get.snackbar('Error uploading Riders Bank Details', e.toString());
    }
  }
  Future<RidersBankDetailsModel?> getRiderBankInfo() async {
    // String phoneNumber = firebaseAuth.currentUser!.phoneNumber.toString().substring(3);
    //
    // String additionalChars = "whizz-ev";
    // uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
    try {
      QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
      QueryDocumentSnapshot doc2 = doc1.docs.first;
      DocumentReference documentReference = doc2.reference;
      CollectionReference collectionReference =
      documentReference.collection('riderBankDetails');
      QuerySnapshot querySnapshot=await collectionReference.get();
      DocumentSnapshot docSnapshot = querySnapshot.docs.first;

      if (docSnapshot.exists) {
        // If there are documents in the collection, get the first one
        Map<String, dynamic> data = docSnapshot.data() as Map<String, dynamic>; // Use 'as' for casting
        return RidersBankDetailsModel.fromJson(data);

      } else {
        // If no documents are found, return null or handle as needed
        return null;
      }
    } catch (e) {
      // Get.snackbar('Error getting Info', e.toString());
      return null;
    }
  }

}