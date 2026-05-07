import 'package:flutter/material.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:get/get.dart';
import 'package:whizz_ev/controllers/attendence_controller.dart';

class RejectedScreen extends StatefulWidget {
  const RejectedScreen({super.key});

  @override
  State<RejectedScreen> createState() => _RejectedScreenState();
}

class _RejectedScreenState extends State<RejectedScreen> {
  final AttendanceController attendanceController =
  Get.put(AttendanceController());
  @override
  void initStbate() {
    // TODO: implement initState
    super.initState();
    attendanceController.getEmergencyContactInfo();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
body: Column(
  crossAxisAlignment: CrossAxisAlignment.center,
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
    Text("your kyc is Rejetced",style: TextStyle(fontSize: 30,fontWeight: FontWeight.bold),),
    SizedBox(height: 20,),
    Text("For Any Query Contact?",style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold),),
    SizedBox(height: 150,),
    GestureDetector(
      onTap: (){
        FlutterPhoneDirectCaller.callNumber(attendanceController.emergencyContact.value.toString());
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.phone),
          SizedBox(width: 20,),
          Text("Customer Support",style: TextStyle(fontSize: 20,fontWeight: FontWeight.w500,color: Colors.blueAccent),),
        ],
      ),
    )
  ],
),
    );
  }
}
