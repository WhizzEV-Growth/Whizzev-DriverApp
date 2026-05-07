import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:whizz_ev/controllers/settlementController.dart';

class PaymentHistory extends StatefulWidget {
  const PaymentHistory({super.key});

  @override
  State<PaymentHistory> createState() => _PaymentHistoryState();
}

class _PaymentHistoryState extends State<PaymentHistory> {
  final controller = Get.put(SettlementController());
  bool isLoading1 = false;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchData();
  }
  Future<String> fetchData() async {
    setState(() {
      isLoading1 = true; // Set isLoading to false to hide the circular progress indicator
    });
    // await controller.fetchUnpaidCollection();
    await controller.fetchallCollection();
    await controller.fetchRentPrice();
    controller.balanceAmount.value=0;
     setState(() {
      isLoading1 = false; // Set isLoading to false to hide the circular progress indicator
    });
    return "Data fetched successfully";
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: GestureDetector(
            onTap: () {
              Get.back();
            },
            child: Icon(
              Icons.arrow_back_ios,
              color: Colors.black,
            )),
        title: Text(
          "Payment History",
          style: TextStyle(color: Colors.black),
        ),
      ),
      body: isLoading1?Center(child: CircularProgressIndicator()):             Obx(
            () {
          return ListView.builder(
            itemCount: controller.collectionData1.length,
            shrinkWrap: true,
            physics: ClampingScrollPhysics(),
            itemBuilder: (context, index) {
              var collection = controller.collectionData1[index].data() as Map<String, dynamic>;
              Timestamp? timestamp = collection['timestamp']  as Timestamp?;
              print(timestamp);
              DateTime? dateTime = timestamp?.toDate();
              String formattedDate = dateTime != null ? DateFormat('d MMMM y').format(dateTime) : "No Date";

              String voucherType=collection['voucherType'];

              // Output the result
              print(formattedDate);
              return Container(
                margin: EdgeInsets.only(bottom: 1),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey,
                      blurRadius: 2
                    )
                  ]
                ),
                child: ListTile(
                  title: Text(formattedDate,style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                      fontSize: 15
                  ),),
                  subtitle: Text(collection['voucherDescription'].toString(),style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: Colors.black
                  ),),
                  trailing: Text("Amount: Rs:- ${collection['voucherValue'].toString()}",style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: voucherType=="Debited" ?Colors.red:Color(0xff8CD253)
                  ),),
                ),
              );
            },
          );
        },
      ),

    );
  }
}
