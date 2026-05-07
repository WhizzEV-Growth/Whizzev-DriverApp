import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:whizz_ev/controllers/attendence_controller.dart';
import 'package:whizz_ev/screens/homepage.dart';
import 'package:whizz_ev/widgets/button.dart';
import 'package:whizz_ev/widgets/input_field.dart';

class UpdateDailytask1 extends StatefulWidget {
  DateTime latestDate;
  UpdateDailytask1({super.key,required this.latestDate});

  @override
  State<UpdateDailytask1> createState() => _UpdateDailytask1State();
}

class _UpdateDailytask1State extends State<UpdateDailytask1> {
  List<IconData> iconList = [
    //list of icons that required by animated navigation bar.
    Icons.home,
    Icons.handshake_outlined,
  ];
  List<String> iconname = [
    //list of icons that required by animated navigation bar.
    "Home", "Settlements"
  ];
  final AttendanceController attendanceController =
  Get.put(AttendanceController());
  final int _bottomNavIndex = 0;
  final TextEditingController _orderReceivedController = TextEditingController();
  final TextEditingController _orderDeliveredController = TextEditingController();
  final TextEditingController _orderCanceledController = TextEditingController();
  final TextEditingController _orderPickupController = TextEditingController();
  final TextEditingController _orderCashController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: GestureDetector(
            onTap: () {
              // Get.back();
            },
            child: Icon(
              Icons.arrow_back_ios,
              color: Colors.black,
            )),
        title: Text(
          "Daily Update".tr,
          style: TextStyle(color: Colors.black),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: 10),
        children: [
          MyInputField(
            title: "Total Order Received".tr,
            hint: "Enter total order received".tr,
            controller: _orderReceivedController,
          ),
          MyInputField(
            title: "Total Delivered Order".tr,
            hint: "Enter total delivered order".tr,
            controller: _orderDeliveredController,
          ),
          MyInputField(
            title: "Total Canceled Order".tr,
            hint: "Enter total canceled order".tr,
            controller: _orderCanceledController,
          ),
          MyInputField(
            title: "Today Pick Up".tr,
            hint: "Enter today pick up".tr,
            controller: _orderPickupController,
          ),
          MyInputField(
            title: "Cash On Delivery".tr,
            hint: "Enter total cash on delivery".tr,
            controller: _orderCashController,
          ),
          SizedBox(height: 25,),
          MyButton(label: "SAVE & SUBMIT".tr, onTap: () async {
            String formattedDateTime = DateFormat("yyyy-MM-dd").format(widget.latestDate).toString();
            attendanceController.uploadDailyUpdate1(formattedDateTime,_orderReceivedController.text, _orderDeliveredController.text,
                _orderCanceledController.text, _orderPickupController.text,
                _orderCashController.text);
            Get.offAll(()=>HomePage());
          })
        ],
      ),

    );

  }
}
