import 'dart:ui'; // Required for ImageFilter

import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';
import 'package:whizz_ev/constants.dart';
import 'package:whizz_ev/controllers/attendence_controller.dart';
import 'package:whizz_ev/model/dailyUpdatemodel.dart';
import 'package:whizz_ev/screens/camera_screen.dart';
import 'package:whizz_ev/screens/camera_screen1.dart';
import 'package:whizz_ev/screens/homepage.dart';
import 'package:whizz_ev/screens/qr_view.dart';
import 'package:whizz_ev/screens/settlement_screen.dart';
import 'package:whizz_ev/screens/update_dailytaskscreen.dart';

class DailyUpdateScreen extends StatefulWidget {
  const DailyUpdateScreen({super.key});

  @override
  State<DailyUpdateScreen> createState() => _DailyUpdateState();
}

class _DailyUpdateState extends State<DailyUpdateScreen> {
  final AttendanceController attendanceController = Get.put(AttendanceController());

  // Updated Icons
  List<IconData> iconList = [
    Icons.dashboard_rounded,
    Icons.account_balance_wallet_rounded,
  ];
  List<String> iconname = ["Home", "Settlements"];
  int _bottomNavIndex = 0;

  bool iseveningAttendanceMarked = false;
  bool ismorningAttendanceMarked = false;
  bool isdailyUpdated = false;

  List<Meeting> _getDataSourceFromFirestore(List<QueryDocumentSnapshot<Map<String, dynamic>>> data) {
    final List<Meeting> meetings = [];
    for (final doc in data) {
      final DateTime captureDateTime = DateTime.parse(doc['captureDateTime']);
      meetings.add(Meeting(
        'Updated',
        captureDateTime,
        captureDateTime,
        const Color(0xFF0F8644),
      ));
    }
    return meetings;
  }

  Future<void> fetchAttendanceData2() async {
    await attendanceController.fetchAttendanceData();
    final List<QueryDocumentSnapshot<Map<String, dynamic>>> attendanceData =
        attendanceController.attendanceData;
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    for (final doc in attendanceData) {
      final captureDateTime = DateTime.parse(doc['captureDateTime']);
      if (captureDateTime.year == todayDate.year &&
          captureDateTime.month == todayDate.month &&
          captureDateTime.day == todayDate.day) {
        ismorningAttendanceMarked = true;
        break;
      }
    }
  }

  Future<void> fetchAttendanceData1() async {
    await attendanceController.fetchAttendanceData1();
    final List<QueryDocumentSnapshot<Map<String, dynamic>>> attendanceData =
        attendanceController.attendanceData1;
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    for (final doc in attendanceData) {
      final captureDateTime = DateTime.parse(doc['captureDateTime']);
      if (captureDateTime.year == todayDate.year &&
          captureDateTime.month == todayDate.month &&
          captureDateTime.day == todayDate.day) {
        iseveningAttendanceMarked = true;
        break;
      }
    }
  }

  Future<void> fetchdailyUpdateData1() async {
    await attendanceController.fetchDailyUpdateData();
    final List<QueryDocumentSnapshot<Map<String, dynamic>>> dailyUpdateData =
        attendanceController.dailyUpdateData;
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    for (final doc in dailyUpdateData) {
      final captureDateTime = DateTime.parse(doc['captureDateTime']);
      if (captureDateTime.year == todayDate.year &&
          captureDateTime.month == todayDate.month &&
          captureDateTime.day == todayDate.day) {
        isdailyUpdated = true;
        break;
      }
    }
  }

  int calculateTotalDeliveredOrdersThisWeek(List<QueryDocumentSnapshot<Map<String, dynamic>>> dailyUpdateData) {
    final today = DateTime.now();
    final startOfWeek = today.subtract(Duration(days: today.weekday - 0));
    final endOfWeek = startOfWeek.add(Duration(days: 8));
    int totalDeliveredOrders = 0;

    for (final doc in dailyUpdateData) {
      final captureDateTime = DateTime.parse(doc['captureDateTime']);
      if (captureDateTime.isAfter(startOfWeek) && captureDateTime.isBefore(endOfWeek)) {
        totalDeliveredOrders += int.tryParse(doc['orderDelivered']) ?? 0;
      }
    }
    return totalDeliveredOrders;
  }

  int calculateTotalCashOnDeliveryThisWeek(List<QueryDocumentSnapshot<Map<String, dynamic>>> dailyUpdateData) {
    final today = DateTime.now();
    final startOfWeek = today.subtract(Duration(days: today.weekday - 0));
    final endOfWeek = startOfWeek.add(Duration(days: 8));
    int totalOrders = 0;

    for (final doc in dailyUpdateData) {
      final captureDateTime = DateTime.parse(doc['captureDateTime']);
      if (captureDateTime.isAfter(startOfWeek) && captureDateTime.isBefore(endOfWeek)) {
        totalOrders += int.tryParse(doc['orderCash']) ?? 0;
      }
    }
    return totalOrders;
  }

  @override
  void initState() {
    super.initState();
    attendanceController.fetchAttendanceData1();
    attendanceController.fetchAttendanceData();
    attendanceController.fetchDailyUpdateData();
  }

  Future<String> fetchData() async {
    await attendanceController.fetchAttendanceData1();
    await attendanceController.fetchAttendanceData();
    await attendanceController.fetchDailyUpdateData();
    await fetchAttendanceData1();
    await fetchAttendanceData2();
    await fetchdailyUpdateData1();
    return "Data fetched successfully";
  }

  void _showDailyUpdateBottomSheet(DateTime date) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      backgroundColor: Colors.white,
      builder: (BuildContext context) {
        return FutureBuilder(
          future: attendanceController.fetchDailyUpdateDataForDate(date),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Container(height: 200, child: Center(child: CircularProgressIndicator()));
            } else if (snapshot.hasError) {
              return Container(height: 200, child: Center(child: Text('Error: ${snapshot.error}')));
            } else {
              final dailyUpdateDataForDate = snapshot.data as List<DailyUpdateModel>;

              if(dailyUpdateDataForDate.isEmpty) {
                return Container(
                    height: 200,
                    child: Center(child: Text("No updates for this date", style: TextStyle(fontSize: 16, color: Colors.grey)))
                );
              }

              return Container(
                padding: EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 50, height: 5,
                      decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)),
                    ),
                    SizedBox(height: 20),
                    Text(
                      'Activity: ${DateFormat.yMMMMd().format(date)}',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF172739)),
                    ),
                    SizedBox(height: 20),
                    for (var update in dailyUpdateDataForDate)
                      Column(
                        children: [
                          _buildDetailRow("Orders Received", update.orderReceived ?? '0'),
                          _buildDetailRow("Orders Delivered", update.orderDelivered ?? '0'),
                          _buildDetailRow("Orders Canceled", update.orderCanceled ?? '0'),
                          _buildDetailRow("Orders Pickup", update.orderPickup ?? '0'),
                          Divider(),
                          _buildDetailRow("Cash Collected", "₹ ${update.orderCash ?? '0'}", isBold: true),
                        ],
                      ),
                  ],
                ),
              );
            }
          },
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 16, color: Colors.grey[700])),
          Text(value, style: TextStyle(fontSize: 18, fontWeight: isBold ? FontWeight.bold : FontWeight.w500, color: Color(0xFF172739))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
        future: fetchData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Scaffold(
              backgroundColor: Color(0xFFF2F6FF),
              body: Center(child: CircularProgressIndicator()),
            );
          } else if (snapshot.hasError) {
            return Scaffold(
              backgroundColor: Color(0xFFF2F6FF),
              appBar: AppBar(title: Text("Error")),
              body: Center(child: Text("Error: ${snapshot.error}")),
            );
          } else {
            return Scaffold(
              extendBody: true,
              extendBodyBehindAppBar: true,
              resizeToAvoidBottomInset: false,
              backgroundColor: Color(0xFFF2F6FF), // New Background
              appBar: AppBar(
                elevation: 0,
                backgroundColor: Colors.transparent,
                centerTitle: true,
                leading: GestureDetector(
                    onTap: () {
                      Get.back();
                    },
                    child: Container(
                      margin: EdgeInsets.only(left: 10),
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)]
                      ),
                      child: Icon(Icons.arrow_back_ios_new, color: Color(0xFF172739), size: 20),
                    )),
                title: Text(
                  "Daily Job Update".tr,
                  style: TextStyle(color: Color(0xFF172739), fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),

              // --- STACK FOR BACKGROUND ---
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
                  SingleChildScrollView(
                    child: Container(
                      margin: EdgeInsets.only(top: 100, left: 16, right: 16, bottom: 100),
                      child: Column(
                        children: [

                          // --- HERO ACTIVITY CARD ---
                          GestureDetector(
                            onTap: () {
                              if (ismorningAttendanceMarked == false) {
                                Get.to(() => FaceCameraScreen());
                              } else if (iseveningAttendanceMarked == false) {
                                Get.to(() => FaceCameraScreen1());
                              } else {
                                if (!isdailyUpdated) {
                                  Get.to(() => UpdateDailytask());
                                }
                              }
                            },
                            child: Container(
                              padding: EdgeInsets.all(25),
                              decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [Color(0xFF0098FF), Color(0xFF013AFD)],
                                  ),
                                  borderRadius: BorderRadius.circular(25),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Color(0xFF0098FF).withOpacity(0.4),
                                      blurRadius: 15,
                                      offset: Offset(0, 10),
                                    )
                                  ]
                              ),
                              height: 220,
                              width: MediaQuery.of(context).size.width,
                              child: Stack(
                                children: [
                                  Positioned(right: -10, top: -10, child: CircleAvatar(radius: 60, backgroundColor: Colors.white.withOpacity(0.1))),

                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text("Today's Activity".tr, style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
                                          SizedBox(height: 5),
                                          Text("Log your deliveries and cash", style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14)),
                                        ],
                                      ),

                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Container(
                                            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                            decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(30),
                                                color: Colors.white,
                                                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)]
                                            ),
                                            child: Row(
                                              children: [
                                                Icon(
                                                  isdailyUpdated ? Icons.check_circle : Icons.pending,
                                                  color: isdailyUpdated ? Colors.green : Colors.orange,
                                                  size: 20,
                                                ),
                                                SizedBox(width: 8),
                                                Text(
                                                  isdailyUpdated ? "Updated".tr : "Pending".tr,
                                                  style: TextStyle(
                                                      color: Color(0xFF172739),
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.bold
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          // Keep original asset if you want, or replace with icon
                                          Image(image: AssetImage("assets/img_18.png"), height: 90,)
                                        ],
                                      )
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),

                          SizedBox(height: 20),

                          // --- STATS GRID ---
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildStatCard(
                                  context,
                                  title: "Cash On Delivery".tr,
                                  value: calculateTotalCashOnDeliveryThisWeek(attendanceController.dailyUpdateData).toString(),
                                  icon: Icons.payments_rounded
                              ),
                              SizedBox(width: 15),
                              _buildStatCard(
                                  context,
                                  title: "Orders Delivered".tr,
                                  value: calculateTotalDeliveredOrdersThisWeek(attendanceController.dailyUpdateData).toString(),
                                  icon: Icons.local_shipping_rounded
                              ),
                            ],
                          ),

                          SizedBox(height: 30),
                          Text("History", style: TextStyle(color: Color(0xFF172739), fontSize: 20, fontWeight: FontWeight.bold)),
                          SizedBox(height: 15),

                          // --- CALENDAR ---
                          Container(
                            height: 400,
                            decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.85),
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(color: Colors.white, width: 2),
                                boxShadow: [
                                  BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 20, offset: Offset(0, 10))
                                ]
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(30),
                              child: Obx(() {
                                final List<QueryDocumentSnapshot<Map<String, dynamic>>> dailyUpdateData =
                                    attendanceController.dailyUpdateData;

                                if (dailyUpdateData.isEmpty) {
                                  return Center(child: Text('No Daily update data found.'.tr, style: TextStyle(color: Colors.grey)));
                                }

                                final meetings = _getDataSourceFromFirestore(dailyUpdateData);

                                return SfCalendar(
                                  view: CalendarView.month,
                                  dataSource: MeetingDataSource(meetings),
                                  backgroundColor: Colors.transparent,
                                  headerStyle: CalendarHeaderStyle(
                                      textStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF172739)),
                                      backgroundColor: Colors.transparent
                                  ),
                                  viewHeaderStyle: ViewHeaderStyle(
                                    dayTextStyle: TextStyle(color: Colors.grey[700], fontWeight: FontWeight.w600),
                                  ),
                                  todayHighlightColor: Color(0xFF4B72FC),
                                  appointmentTextStyle: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 10,
                                  ),
                                  onTap: (CalendarTapDetails details){
                                    if (details.targetElement == CalendarElement.calendarCell && details.appointments != null && details.appointments!.isNotEmpty) {
                                      _showDailyUpdateBottomSheet(details.date!);
                                    }
                                  },
                                  cellEndPadding: 2,
                                  monthViewSettings: MonthViewSettings(
                                      appointmentDisplayMode: MonthAppointmentDisplayMode.appointment,
                                      agendaStyle: AgendaStyle(
                                        backgroundColor: Colors.transparent,
                                        dateTextStyle: TextStyle(color: Color(0xFF172739)),
                                        dayTextStyle: TextStyle(color: Color(0xFF172739)),
                                      )
                                  ),
                                );
                              }),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // --- BOTTOM NAV ---
              bottomNavigationBar: Container(
                decoration: BoxDecoration(color: Colors.transparent),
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
                          size: 28,
                          color: isActive ? Colors.white : Colors.white.withOpacity(0.6),
                        ),
                        const SizedBox(height: 4),
                        Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              iconname[index],
                              style: TextStyle(
                                fontSize: 12,
                                color: isActive ? Colors.white : Colors.white.withOpacity(0.6),
                              ),
                            ))
                      ],
                    );
                  },
                  height: 80,
                  activeIndex: _bottomNavIndex,
                  gapLocation: GapLocation.center,
                  notchMargin: 8,
                  elevation: 0,
                  gapWidth: 100,
                  leftCornerRadius: 32,
                  rightCornerRadius: 32,
                  notchSmoothness: NotchSmoothness.smoothEdge,
                  onTap: (index) {
                    setState(() {
                      _bottomNavIndex = index;
                      if (index == 0) {
                        Get.to(() => HomePage());
                      }
                      else {
                        Get.to(() => SettlementsScreen());
                      }
                    });
                  },
                  backgroundColor: Color(0xFF172739),
                ),
              ),

              // --- FAB ---
              floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
              floatingActionButton: Container(
                height: 70,
                width: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                      colors: [Color(0xFF4B72FC), Color(0xFF2E5BFF)]),
                  boxShadow: [
                    BoxShadow(
                        color: Color(0xFF4B72FC).withOpacity(0.4),
                        blurRadius: 15,
                        offset: Offset(0, 8))
                  ],
                ),
                child: FloatingActionButton(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  onPressed: () {
                    Get.to(() => QRViewExample());
                  },
                  child: Icon(Icons.qr_code_scanner_rounded, size: 30),
                ),
              ),
            );
          }
        }
    );
  }

  // --- FIXED CARD WIDGET ---
  Widget _buildStatCard(BuildContext context, {required String title, required String value, required IconData icon}) {
    return Expanded(
      child: Container(
        height: 160,
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(color: Colors.grey.withOpacity(0.08), blurRadius: 15, offset: Offset(0, 5))
            ]
        ),
        child: Stack(
          children: [
            Positioned(
              right: -10, bottom: -10,
              child: Icon(icon, size: 80, color: Color(0xFFF2F6FF)),
            ),

            // USE COLUMN WITH MAIN AXIS ALIGNMENT FOR SPACING
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Badge
                Align(
                  alignment: Alignment.topRight,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                        color: Color(0xFF4B72FC),
                        borderRadius: BorderRadius.only(
                            topRight: Radius.circular(18),
                            bottomLeft: Radius.circular(10)
                        )
                    ),
                    child: Text(
                        "Weekly".tr,
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10)
                    ),
                  ),
                ),

                // Content Padding
                Padding(
                  padding: const EdgeInsets.only(left: 15.0, right: 15.0, bottom: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                            color: Color(0xFFF2F6FF),
                            borderRadius: BorderRadius.circular(10)
                        ),
                        child: Icon(icon, color: Color(0xFF4B72FC), size: 20),
                      ),
                      SizedBox(height: 10),

                      // TITLE - WITH WRAPPING
                      Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.grey[600], fontSize: 12, fontWeight: FontWeight.w600)
                      ),
                      SizedBox(height: 5),

                      // VALUE - WITH FITTED BOX
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                            value,
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF172739))
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class MeetingDataSource extends CalendarDataSource {
  MeetingDataSource(List<Meeting> source) {
    appointments = source;
  }
  @override
  DateTime getStartTime(int index) => _getMeetingData(index).from;

  @override
  DateTime getEndTime(int index) => _getMeetingData(index).to;

  @override
  String getSubject(int index) => _getMeetingData(index).eventName;

  @override
  Color getColor(int index) => _getMeetingData(index).background;

  Meeting _getMeetingData(int index) {
    final dynamic meeting = appointments![index];
    late final Meeting meetingData;
    if (meeting is Meeting) {
      meetingData = meeting;
    }
    return meetingData;
  }
}

class Meeting {
  Meeting(this.eventName, this.from, this.to, this.background);
  String eventName;
  DateTime from;
  DateTime to;
  Color background;
}