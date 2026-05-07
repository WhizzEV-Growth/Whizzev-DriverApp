import 'dart:async';

import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:amplify_storage_s3/amplify_storage_s3.dart'; // Import this for S3 options
import 'package:cloud_firestore/cloud_firestore.dart' as fireStore1;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:whizz_ev/constants.dart';
import 'package:whizz_ev/model/settlementModel.dart';

class SettlementController extends GetxController {
  // String uniqueId="";
  var collectionData = <QueryDocumentSnapshot>[].obs;
  var collectionData1 = <QueryDocumentSnapshot>[].obs;
  var bannerData = <QueryDocumentSnapshot>[].obs;
  var collectionData2 = <QueryDocumentSnapshot>[].obs;

  Rx<num?> balanceAmount = Rx<num?>(0.00);
  Rx<DateTime> currentTime = DateTime.now().obs;

  Rx<String?> vehicleAssign = Rx<String?>('not assigned');
  Rx<num?> advanceAmount1 = Rx<num?>(0.00);
  Rx<String?> bannerpic = Rx<String?>(null);
  Rx<num?> storeRent = Rx<num?>(0.00);
  Rx<num?> deviceImei = Rx<num?>(0);
  Rx<String?> username = Rx<String?>(null);
  Rx<String?> customer_authentication_id = Rx<String?>(null);
  Rx<String?> auto_debit_access_key = Rx<String?>(null);
  Rx<String?> id = Rx<String?>(null);
  Rx<String?>  password = Rx<String?>(null);
  Rx<bool?>  vehicleIOT = Rx<bool?>(true);
  var days = 0.obs;
  Timer? timer;
  var hours = 0.obs;
  var minutes = 0.obs;
  var seconds = 0.obs;
  RxInt numberOfUnpaidRentDocs = 0.obs;
  Rx<int?> unpaidLimit = Rx<int?>(0);
  Rx<int?> mobile =Rx<int?>(0);
  Rx<String?> firstname =Rx<String?>('demo');
  Rx<String?> email =Rx<String?>('demo');

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Map<String, int> getTimeLeftInDay() {
    final DateTime now = currentTime.value;
    final DateTime endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
    final Duration timeRemaining = endOfDay.difference(now);

    final int hours = timeRemaining.inHours;
    final int minutes = timeRemaining.inMinutes.remainder(60);
    final int seconds = timeRemaining.inSeconds.remainder(60);

    return {
      'hours': hours,
      'minutes': minutes,
      'seconds': seconds,
    };
  }

  Future<void> getunpaidLimitInfo() async {
    try {
      fireStore1.QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
      fireStore1.QueryDocumentSnapshot doc2 = doc1.docs.first;
      fireStore1.DocumentReference documentReference = doc2.reference;
      fireStore1.DocumentSnapshot snapshot = await documentReference.get();

      print((snapshot.data()! as dynamic)['RiderApprovalStatus']);
      unpaidLimit.value=int.parse((snapshot.data()! as dynamic)['unpaidLimit']);
      print('unpaid Limit ${unpaidLimit.value}');
    } catch (e) {
      return;
    }
  }

  Future<void> startCountdown() async {
    timer?.cancel();
    final timeleft=getTimeLeftInDay();
    print('unpaid Limit${unpaidLimit.value}');
    if((-1*unpaidLimit.value!.toInt()*storeRent.value!.toInt())>advanceAmount1.value!.toInt() || vehicleAssign.value=='not assigned'){
      days.value=0;
      hours.value=0;
      minutes.value=0;
      seconds.value=0;
    }else{
      days.value=(((advanceAmount1.value!.toInt() - (-1*unpaidLimit.value!.toInt()*storeRent.value!.toInt())) ~/ storeRent.value!.toInt()).toInt())-1;
      hours.value=timeleft['hours']!;
      minutes.value=timeleft['minutes']!;
      seconds.value=timeleft['seconds']!;
    }

    print(seconds.value);
    timer = Timer.periodic(Duration(seconds: 1), (_) {
      if (seconds.value > 0) {
        seconds.value--;
      } else {
        if (minutes.value > 0) {
          minutes.value--;
          seconds.value = 59;
        } else {
          if (hours.value > 0) {
            hours.value--;
            minutes.value = 59;
            seconds.value = 59;
          } else {
            if (days.value > 0) {
              days.value--;
              hours.value = 23;
              minutes.value = 59;
              seconds.value = 59;
            } else {
              timer?.cancel();
            }
          }
        }
      }
    });
  }

  Future<void> fetchSettlementLast7Days() async {
    try {
      DateTime sevenDaysAgo = DateTime.now().subtract(Duration(days: 7));
      fireStore1.QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
      fireStore1.QueryDocumentSnapshot doc2 = doc1.docs.first;
      fireStore1.DocumentReference documentReference = doc2.reference;
      final fireStore1.QuerySnapshot querySnapshot = await documentReference
          .collection('settlements')
          .where('timestamp', isGreaterThanOrEqualTo: sevenDaysAgo)
          .where('timestamp', isNull: false)
          .orderBy('timestamp', descending: true)
          .get();

      collectionData.assignAll(querySnapshot.docs);
      print(querySnapshot.docs);
    } catch (e) {
      print('Error fetching data: $e');
    }
  }

  // WARNING: If your Webhook is active, using this function alongside it will cause double credits.
  // It is safer to rely on the webhook for "Success" payments.
  Future<void> addSettlement(
      String uniqueId1,
      num voucherValue,
      final String voucherDescription,
      final String voucherType,
      String voucherStatus,
      Map<dynamic, dynamic>? payment) async {

    SetllementModel setllementModel=SetllementModel(settlementId: uniqueId1, voucherValue: voucherValue, timestamp: FieldValue.serverTimestamp(), voucherDescription: voucherDescription, voucherType: voucherType,voucherStatus: voucherStatus);
    fireStore1.QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
    fireStore1.QueryDocumentSnapshot doc2 = doc1.docs.first;
    fireStore1.DocumentReference documentReference = doc2.reference;

    await documentReference
        .collection('settlements')
        .doc(uniqueId1)
        .set(
      setllementModel.toJson(),
      SetOptions(merge: true),
    );
    await documentReference
        .collection('settlements')
        .doc(uniqueId1)
        .set(
      {
        'payment_response':payment,
      },
      SetOptions(merge: true),
    );
  }

  // WARNING: Ensure you don't call this if the Webhook is also updating the balance.
  Future<void> updateAdvance(int amount) async {
    fireStore1.QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
    fireStore1.QueryDocumentSnapshot doc2 = doc1.docs.first;
    fireStore1.DocumentReference documentReference = doc2.reference;
    await documentReference.set(
      {
        'advance': amount,
      },
      SetOptions(merge: true),
    );
  }

  Future<void> updateVehicleIOT() async {
    await FirebaseFirestore.instance
        .collection('vehicleDetails')
        .where('registrationNumber', isEqualTo: vehicleAssign.value.toString())
        .get()
        .then((fireStore1.QuerySnapshot querySnapshot) {
      for (var doc in querySnapshot.docs) {
        FirebaseFirestore.instance
            .collection('vehicleDetails')
            .doc(doc.id)
            .update(
          {
            'vehicleIOT': true,
          },
        );
      }
    });
  }

  Future<void> updateautodebit(String autoDebitAccessKey,String customerAuthenticationId) async {
    await FirebaseFirestore.instance
        .collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get()
        .then((fireStore1.QuerySnapshot querySnapshot) {
      for (var doc in querySnapshot.docs) {
        FirebaseFirestore.instance
            .collection('rider')
            .doc(doc.id)
            .update(
          {
            'auto_debit_access_key': autoDebitAccessKey,
            'customer_authentication_id':customerAuthenticationId
          },
        );
      }
    });
  }

  void updateCurrentTime() {
    currentTime.value = DateTime.now();
  }

  Future<void> fetchallCollection() async {
    try {
      fireStore1.QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
      fireStore1.QueryDocumentSnapshot doc2 = doc1.docs.first;
      fireStore1.DocumentReference documentReference = doc2.reference;
      final fireStore1.QuerySnapshot querySnapshot = await documentReference.collection('settlements').get();

      collectionData1.assignAll(querySnapshot.docs);
      print(querySnapshot.docs);
    } catch (e) {
      print('Error fetching data: $e');
    }
  }

  Future<void> fetchallSettlements() async {
    try {
      fireStore1.QuerySnapshot doc1 = await _firestore.collectionGroup('settlements').get();
      print('collection group $doc1');
    } catch (e) {
      print('Error fetching data: $e');
    }
  }

  Future<void> fetchNumberOfUnpaidRentDocs() async {
    try {
      fireStore1.QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
      fireStore1.QueryDocumentSnapshot doc2 = doc1.docs.first;
      fireStore1.DocumentReference documentReference = doc2.reference;
      fireStore1.QuerySnapshot querySnapshot = await documentReference.collection('settlements').where('isPaid', isEqualTo: false)
          .where('voucherDescription', isEqualTo: 'Rent')
          .get();

      numberOfUnpaidRentDocs.value = querySnapshot.docs.length;
      print("${numberOfUnpaidRentDocs.value}numberOfUnpaidRentDocs.value");
      collectionData2.assignAll(querySnapshot.docs);

    } catch (e) {
      print('Error fetching documents: $e');
    }
  }

  Future<void> fetchRentPrice() async {
    try {
      fireStore1.QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();
      fireStore1.QueryDocumentSnapshot doc2 = doc1.docs.first;
      fireStore1.DocumentReference documentReference = doc2.reference;
      fireStore1.DocumentSnapshot doc = await documentReference.get();

      var data = doc.data() as dynamic;
      advanceAmount1.value = (data != null && data.containsKey('advance')) ? data['advance'] : 0.0;
      print('FIX: advance fetched = ${advanceAmount1.value}');

      String? vehicle=(doc.data()! as dynamic)['selectVehicle'];
      mobile.value=(doc.data()! as dynamic)['mobile'];
      email.value=(doc.data()! as dynamic)['email'];
      auto_debit_access_key.value=(doc.data()! as dynamic)['auto_debit_access_key'];
      customer_authentication_id.value=(doc.data()! as dynamic)['customer_authentication_id'];
      id.value=(doc.data()! as dynamic)['id'];
      firstname.value=(doc.data()! as dynamic)['firstname'];
      print(firstname.value);

      if(vehicle=='not assigned' || vehicle==null){
        vehicleAssign.value=vehicle;
        fireStore1.QuerySnapshot doc2 = await _firestore.collection('broadcastCredentials').where('credentialSite',isEqualTo:'Roadcast').get();
        username.value=(doc2.docs.first.data()! as dynamic)['userName'];
        password.value=(doc2.docs.first.data()! as dynamic)['password'];
      }else{
        vehicleAssign.value=vehicle;
        fireStore1.QuerySnapshot doc1 = await _firestore.collection('vehicleDetails').where('registrationNumber',isEqualTo: vehicle).get();
        storeRent.value=(doc1.docs.first.data()! as dynamic)['vehicleDailyRent'];
        print('vehicleDailyRent=${storeRent.value}');
        deviceImei.value=(doc1.docs.first.data()! as dynamic)['vehicleImeiNumber'];
        vehicleIOT.value=(doc1.docs.first.data()! as dynamic)['vehicleIOT'];
        unpaidLimit.value=(doc1.docs.first.data()! as dynamic)['unpaidLimit'];
        print('unpaidLimit=${unpaidLimit.value}');
        print(storeRent.value);
        fireStore1.QuerySnapshot doc2 = await _firestore.collection('broadcastCredentials').where('credentialSite',isEqualTo:'Roadcast').get();
        username.value=(doc2.docs.first.data()! as dynamic)['userName'];
        password.value=(doc2.docs.first.data()! as dynamic)['password'];
        print(password.value);
      }
      vehicleAssign.value=vehicle;
    } catch (e) {
      print("--- ERROR IN fetchRentPrice ---");
      print(e);
      print("---------------------------------");
    }
  }

  // --- UPDATED BANNER FETCHING ---
  Future<void> fetchallBanner() async {
    try {
      fireStore1.QuerySnapshot doc1 = await _firestore.collection('rider').where('mobile',isEqualTo: int.parse(firebaseAuth.currentUser!.phoneNumber.toString().substring(3))).get();

      fireStore1.CollectionReference collectionReference = _firestore.collection('riderAppBanner');
      fireStore1.QuerySnapshot querySnapshot = await collectionReference.get();

      if (querySnapshot.docs.isNotEmpty) {
        DocumentSnapshot docSnapshot = querySnapshot.docs.first;
        String? key = (docSnapshot.data()! as dynamic)['bannerLink'];

        if (key != null) {
          print('key $key');
          // Added expiration options
          final result1 = await Amplify.Storage.getUrl(
            path: StoragePath.fromString(key),
            options: const StorageGetUrlOptions(
              pluginOptions: S3GetUrlPluginOptions(
                expiresIn: Duration(days: 1),
              ),
            ),
          ).result;

          final url = result1.url.toString();
          print(url);
          bannerpic.value = url;
        } else {
          print('Error: key is null');
        }
      }
    } catch (e) {
      print('Error fetching banner: $e');
    }
  }
}