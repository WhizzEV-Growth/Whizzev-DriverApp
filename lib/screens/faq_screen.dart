import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  List<String> question = [
    //list of icons that required by animated navigation bar.
    "What is business of WHIZZ EV?".tr,"What cities does Whizz EV operate in?".tr,
    "What types of EV models are offered by Whizz EV?".tr,
    "How can a rider obtain a vehicle from Whizz EV?".tr,
    "What documents are required for allotment of a vehicle?".tr,
    "What are the modes of payment?".tr,
  ];
  List<String> answer = [
    //list of icons that required by animated navigation bar.
    "Whizz EV provides electric vehicles on lease to riders. we collaborate with different OEMs to acquire the most optimal electric vehicles for our riders. We work in partnership with various last mile delivery partners. We connect our riders with these partners, facilitating them to earn a substantial income and contribute towards greener planet by reducing pollution.".tr,
  "Currently, we provide our services in Delhi and Gurugram, and we have plans to expand to Noida, Ghaziabad, and Faridabad in the near future.".tr,
    "At Whizz EV, we offer a range of electric vehicles, slow speed unregistered ones and high speed registered ones, including both chargeable battery vehicles and swappable battery vehicles. When it comes to chargeable battery vehicles, we supply a charger that enables you to conveniently charge the battery at your preferred time. As for swappable battery vehicles, we have established partnerships at several key locations in Delhi NCR, allowing riders to quickly exchange their depleted battery for a fully charged one within a matter of minutes.".tr,
    "To acquire a vehicle, you must visit the Whizz hub, where you will receive step-by-step guidance to complete the process. This involves downloading the mobile app, registering by providing basic information and uploading all necessary documents, creating a client ID, making the advance payment, and finally obtaining the vehicle.".tr,
    "We need your Aadhaar card, Pan card, Driving license, 2 photos and some basic details for allotment.".tr,
    "We accept payment through UPI, and bank transfer through NEFT".tr,
  ];
  int selected = 0;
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
          "FAQs".tr,
          style: TextStyle(color: Colors.black,fontWeight: FontWeight.w600),
        ),
      ),
      body: Container(
        margin: EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
                margin: EdgeInsets.only(top: 20),
                child: Text(
                  "Top Questions".tr,
                  style: TextStyle(fontSize: 17, color: Colors.grey),
                )),
            Expanded(
              child: ListView.builder(
                key: Key('builder ${selected.toString()}'), //attention

                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
    itemCount: question.length,
    itemBuilder: (context, index) {
                  return  ExpansionTile(
                    key: Key(index.toString()), //attention
                    initiallyExpanded: index == selected,
                    title: Text(
                      question[index],
                      style:
                      TextStyle(fontSize: 19, fontWeight: FontWeight.w400),
                    ),
                    trailing: const Icon(Icons.keyboard_arrow_down),
                    onExpansionChanged: ((newState) {
                      if (newState) {
                        setState(() {
                          Duration(seconds: 20000);
                          selected = index;
                        });
                      } else {
                        setState(() {
                          selected = -1;
                        });
                      }
                    }),
                    children: [
                      Container(
                        margin: EdgeInsets.symmetric(horizontal: 7),
                        padding: EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: Colors.grey.shade100,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.shade100,
                              blurRadius: 15.0, // soften the shadow
                              spreadRadius: 5.0, //extend the shadow
                              offset: Offset(
                                5.0, // Move to right 5  horizontally
                                5.0, // Move to bottom 5 Vertically
                              ),
                            )
                          ],
                        ),
                        child: Text(
                         answer[index],
                          textAlign: TextAlign.justify,
                          style: TextStyle(
                              height: 1.5,
                              fontSize: 19,
                              fontWeight: FontWeight.w400),
                        ),
                      )
                    ],

                  );
    }
              ),
            )
          ],
        ),
      ),
    );
  }
}
