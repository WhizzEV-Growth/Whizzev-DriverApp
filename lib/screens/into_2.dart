import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:whizz_ev/constants.dart';
import 'package:whizz_ev/screens/intro_3.dart';


class Intro2 extends StatefulWidget {
  const Intro2({super.key});

  @override
  State<Intro2> createState() => _Intro2State();
}

class _Intro2State extends State<Intro2> {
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
                  image: AssetImage('assets/img_3.png')),
              // SizedBox(
              //   height: 90,
              // ),
              Column(
                children: [
                  Text(
                    "Quick Payment",
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "Settlements",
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

                            Get.off(Intro3(),transition:Transition.rightToLeftWithFade);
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
