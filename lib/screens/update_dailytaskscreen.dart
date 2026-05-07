import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:whizz_ev/controllers/attendence_controller.dart';
import 'package:whizz_ev/screens/daily_updatedashboard.dart';
import 'package:whizz_ev/screens/homepage.dart';
import 'package:whizz_ev/screens/qr_view.dart';
import 'package:whizz_ev/screens/settlement_screen.dart';
import 'package:whizz_ev/widgets/button.dart';
import 'package:whizz_ev/widgets/input_field.dart';

class UpdateDailytask extends StatefulWidget {
  const UpdateDailytask({super.key});

  @override
  State<UpdateDailytask> createState() => _UpdateDailytaskState();
}

class _UpdateDailytaskState extends State<UpdateDailytask> {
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
  int _bottomNavIndex = 0;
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
              Get.back();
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
            attendanceController.uploadDailyUpdate(_orderReceivedController.text, _orderDeliveredController.text,
                _orderCanceledController.text, _orderPickupController.text,
                _orderCashController.text);
            Get.offAll(()=>DailyUpdateScreen());
          })
        ],
      ),
      bottomNavigationBar: SizedBox(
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
                  size: 25,
                  color: Colors.white,
                ),
                const SizedBox(height: 4),
                Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      iconname[index].tr,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.white,
                      ),
                    ))
              ],
            );
          },
          height: 80,
          activeIndex: _bottomNavIndex,
          gapLocation: GapLocation.center,
          notchMargin: 06,
          gapWidth: 110,
          leftCornerRadius: 32,
          rightCornerRadius: 32,
          notchSmoothness: NotchSmoothness.defaultEdge,
          onTap: (index) {
            setState(() {
              _bottomNavIndex = index;
              if(index==0){
                Get.to(HomePage());}
              else{
                Get.to(SettlementsScreen());
              }
              print(_bottomNavIndex);
            });
          },
          backgroundColor: Color(0xFF728adf),
        ),
      ),
      resizeToAvoidBottomInset: false,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: SizedBox(
        height: 100,
        width: 100,
        child: ClipOval(
          child: FloatingActionButton(
            onPressed: () {
              Get.to(QRViewExample());
            },
            child: Image(
              image: AssetImage('assets/img_13.png'),
            ),
          ),
        ),
      ),
    );

  }
}
