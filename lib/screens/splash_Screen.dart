import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:whizz_ev/constants.dart';
import 'package:whizz_ev/controllers/auth_controller.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final AuthController authController = Get.put(AuthController());

  Future<void> checkFirstTimeLogin() async {
  }
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    Timer(Duration(seconds: 3),()=>authController.checkLoginStatus(firebaseAuth.currentUser));
  }
  @override
  Widget build(BuildContext context) {
    checkFirstTimeLogin();
    return Scaffold(
backgroundColor: Colors.white,
        body: Center(
          child: Container(
            child: Image(
              image: AssetImage(
                'assets/img_1.png'
              ),
            ),
          ),
        )
    );
  }
}