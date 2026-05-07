import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:whizz_ev/constants.dart';
import 'package:whizz_ev/screens/into_2.dart';

class Intro1 extends StatefulWidget {
  const Intro1({super.key});

  @override
  State<Intro1> createState() => _Intro1State();
}

class _Intro1State extends State<Intro1> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        margin: EdgeInsets.only(left: 25, right: 25,bottom: 30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Center(
              child: Image(
                  height: 150,
                  image: AssetImage('assets/img_1.png')),
            ),
            Image(
                height: 350,
                image: AssetImage('assets/img_2.png')),
            // SizedBox(
            //   height: 90,
            // ),
            Column(
              children: [
                Text(
                  "Get Live Vehicle",
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                ),
                Text(
                  "Details",
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            // SizedBox(
            //   height: 60,
            // ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                SizedBox(
                  width: 150,
                  height: 50,
                  child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: buttonColor,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(50))),
                      onPressed: ()  {

                            Get.to(()=>Intro2(),transition:Transition.rightToLeftWithFade );
                          },
                      child: Text("Continue",style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18
                      ),)
                        ),
                ),
  ]
                      // Navigator.pushNamed(context, 'verify');
                    )

              ],
            )

        ),
    );
  }
}
