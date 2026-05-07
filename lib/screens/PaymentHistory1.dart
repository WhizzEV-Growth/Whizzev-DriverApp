import 'dart:ui'; // Required for ImageFilter

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:whizz_ev/controllers/settlementcontroller1.dart';

class PaymentHistory1 extends StatefulWidget {
  const PaymentHistory1({super.key});

  @override
  State<PaymentHistory1> createState() => _PaymentHistory1State();
}

class _PaymentHistory1State extends State<PaymentHistory1> {
  final controller = Get.put(SettlementController1());
  late ScrollController scrollController;
  late RefreshController refreshController;

  @override
  void dispose() {
    print("Dispose called");
    // *** FIX: Dispose the RefreshController to prevent the crash ***
    refreshController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    scrollController = ScrollController();
    refreshController = RefreshController(initialRefresh: false);
    fetchData();
    scrollController.addListener(_scrollListener);
  }

  void _scrollListener() {
    if (scrollController.hasClients && scrollController.position.pixels == scrollController.position.maxScrollExtent) {
      print("Reached end of list. Fetching more data...");
      fetchData();
    }
  }

  Future<void> fetchData() async {
    if (!controller.isLoading && controller.hasMoreData) {
      print("Fetching more data...");
      await controller.fetchAllCollection();
    } else {
      print("No more data to fetch.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Color(0xFFF2F6FF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: true,
        leadingWidth: 70,
        leading: Padding(
          padding: const EdgeInsets.only(left: 10.0),
          child: GestureDetector(
            onTap: () {
              print("Back button tapped");
              // *** FIX: Use standard Navigator to avoid GetX Snackbar crash ***
              Navigator.of(context).pop(true);
            },
            child: Container(
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, 2))
                  ]
              ),
              child: Center(
                child: Icon(Icons.arrow_back_ios_new, color: Color(0xFF172739), size: 20),
              ),
            ),
          ),
        ),
        title: Text(
          "Payment History",
          style: TextStyle(color: Color(0xFF172739), fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),

      // ... rest of your body code remains the same ...
      body: Stack(
        children: [
          // 1. Ambient Background
          Positioned(
            top: -100, left: -100,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
              child: Container(
                height: 300, width: 300,
                decoration: BoxDecoration(shape: BoxShape.circle, color: Color(0xFF4B72FC).withOpacity(0.2)),
              ),
            ),
          ),
          Positioned(
            bottom: 100, right: -50,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
              child: Container(
                height: 200, width: 200,
                decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.purple.withOpacity(0.15)),
              ),
            ),
          ),

          // 2. Main Content
          SmartRefresher(
            controller: refreshController,
            onRefresh: () async {
              controller.resetPagination();
              await fetchData();
              refreshController.refreshCompleted();
            },
            onLoading: () async {
              await fetchData();
              refreshController.loadComplete();
            },
            enablePullUp: true,
            enablePullDown: true,
            child: Obx(() {
              if (controller.collectionData1.isEmpty && !controller.isLoading) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history, size: 80, color: Colors.grey[300]),
                      SizedBox(height: 10),
                      Text("No transaction history", style: TextStyle(color: Colors.grey, fontSize: 16)),
                    ],
                  ),
                );
              }

              return ListView.builder(
                controller: scrollController,
                itemCount: controller.collectionData1.length + 1,
                padding: EdgeInsets.only(top: 110, left: 16, right: 16, bottom: 20),
                shrinkWrap: true,
                physics: ClampingScrollPhysics(),
                itemBuilder: (context, index) {
                  if (index < controller.collectionData1.length) {
                    var collection = controller.collectionData1[index].data() as Map<String, dynamic>;
                    Timestamp? timestamp = collection['timestamp'] as Timestamp?;
                    DateTime? dateTime = timestamp?.toDate();
                    String formattedDate = dateTime != null ? DateFormat('d MMM y, h:mm a').format(dateTime) : "No Date";

                    String status = collection['voucherStatus'].toString();
                    Color statusColor;
                    IconData statusIcon;

                    if (status == "success" || status == "authorized" || status == "Success" || status == "success/cash") {
                      statusColor = Color(0xff8CD253);
                      statusIcon = Icons.check_circle;
                    } else if (status == "pending") {
                      statusColor = Colors.orange;
                      statusIcon = Icons.access_time_filled;
                    } else {
                      statusColor = Colors.redAccent;
                      statusIcon = Icons.error;
                    }

                    return Container(
                      margin: EdgeInsets.only(bottom: 15),
                      decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(color: Colors.grey.withOpacity(0.08), blurRadius: 15, offset: Offset(0, 5))
                          ]
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(statusIcon, color: statusColor, size: 24),
                            ),
                            SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    collection['voucherDescription'].toString(),
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF172739)),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    formattedDate,
                                    style: TextStyle(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  "₹ ${collection['voucherValue'].toString()}",
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: statusColor),
                                ),
                                SizedBox(height: 4),
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                      color: statusColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(5)
                                  ),
                                  child: Text(
                                    status.toUpperCase(),
                                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: statusColor),
                                  ),
                                ),
                              ],
                            )
                          ],
                        ),
                      ),
                    );
                  } else {
                    return controller.isLoading
                        ? Padding(padding: const EdgeInsets.all(20.0), child: Center(child: CircularProgressIndicator()))
                        : Container();
                  }
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}