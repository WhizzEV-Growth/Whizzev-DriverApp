import 'dart:ui'; // Required for Glassmorphism blur

import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';
import 'package:whizz_ev/controllers/attendence_controller.dart';
import 'package:whizz_ev/screens/camera_screen.dart';
import 'package:whizz_ev/screens/camera_screen1.dart';
import 'package:whizz_ev/screens/homepage.dart';
import 'package:whizz_ev/screens/qr_view.dart'; // Ensure you have this import for QRViewExample
import 'package:whizz_ev/screens/settlement_screen.dart';

// *** RENAMED TO MATCH HOME PAGE NAVIGATION ***
class DailyUpdateScreen extends StatefulWidget {
  const DailyUpdateScreen({super.key});

  @override
  State<DailyUpdateScreen> createState() => _DailyUpdateScreenState();
}

class _DailyUpdateScreenState extends State<DailyUpdateScreen> {
  final AttendanceController imageController = Get.put(AttendanceController());

  // Navigation Icons
  List<IconData> iconList = [
    Icons.dashboard_rounded,
    Icons.account_balance_wallet_rounded,
  ];
  List<String> iconname = ["Home", "Settlements"];
  int _bottomNavIndex = 0;

  bool ismorningAttendanceMarked = false;
  bool iseveningAttendanceMarked = false;

  List<Meeting> _getDataSourceFromFirestore(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> data) {
    final List<Meeting> meetings = [];
    for (final doc in data) {
      final DateTime captureDateTime = DateTime.parse(doc['captureDateTime']);

      meetings.add(Meeting(
        'Present',
        captureDateTime,
        captureDateTime,
        const Color(0xFF0F8644),
      ));
    }
    return meetings;
  }

  Future<void> fetchAttendanceData1() async {
    await imageController.fetchAttendanceData();
    final List<QueryDocumentSnapshot<Map<String, dynamic>>> attendanceData =
        imageController.attendanceData;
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

  Future<void> fetchAttendanceData2() async {
    await imageController.fetchAttendanceData1();
    final List<QueryDocumentSnapshot<Map<String, dynamic>>> attendanceData =
        imageController.attendanceData1;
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

  @override
  void initState() {
    super.initState();
  }

  Future<String> fetchData() async {
    await imageController.fetchAttendanceData();
    await imageController.fetchAttendanceData1();
    await fetchAttendanceData1();
    await fetchAttendanceData2();
    return "Data fetched successfully";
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
            backgroundColor: Color(0xFFF2F6FF),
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
                "Daily Entry",
                style: TextStyle(color: Color(0xFF172739), fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),

            // --- NEW UI STACK ---
            body: Stack(
              children: [
                // 1. Ambient Background
                Positioned(
                  top: -100,
                  left: -100,
                  child: ImageFiltered(
                    imageFilter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
                    child: Container(
                      height: 300,
                      width: 300,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFF4B72FC).withOpacity(0.2),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 100,
                  right: -50,
                  child: ImageFiltered(
                    imageFilter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
                    child: Container(
                      height: 200,
                      width: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.purple.withOpacity(0.15),
                      ),
                    ),
                  ),
                ),

                // 2. Content
                SingleChildScrollView(
                  child: Container(
                    margin: EdgeInsets.only(top: 100, left: 20, right: 20, bottom: 100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Mark Attendance", style: TextStyle(color: Colors.grey[600], fontSize: 16, fontWeight: FontWeight.bold)),
                        SizedBox(height: 15),

                        // MORNING CARD
                        _buildGlassCard(
                          title: "Morning Shift",
                          status: ismorningAttendanceMarked ? "Marked" : "Pending",
                          isDone: ismorningAttendanceMarked,
                          icon: Icons.wb_sunny_rounded,
                          gradient: [Color(0xFF0098FF), Color(0xFF013AFD)],
                          onTap: () {
                            if (!ismorningAttendanceMarked) {
                              Get.to(() => FaceCameraScreen());
                            }
                          },
                        ),

                        SizedBox(height: 15),

                        // EVENING CARD
                        _buildGlassCard(
                          title: "Evening Shift",
                          status: iseveningAttendanceMarked ? "Marked" : "Pending",
                          isDone: iseveningAttendanceMarked,
                          icon: Icons.nights_stay_rounded,
                          gradient: [Color(0xFFFF9966), Color(0xFFFF5E62)],
                          onTap: () {
                            if (ismorningAttendanceMarked == false) {
                              Get.snackbar(
                                  "Attendance", "Morning attendance not marked",
                                  snackPosition: SnackPosition.TOP, backgroundColor: Colors.white);
                            } else {
                              if (!iseveningAttendanceMarked) {
                                Get.to(() => FaceCameraScreen1());
                              }
                            }
                          },
                        ),

                        SizedBox(height: 30),
                        Text("History", style: TextStyle(color: Color(0xFF172739), fontSize: 20, fontWeight: FontWeight.bold)),
                        SizedBox(height: 15),

                        // CALENDAR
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
                              final List<QueryDocumentSnapshot<Map<String, dynamic>>> attendanceData =
                                  imageController.attendanceData;

                              if (attendanceData.isEmpty) {
                                return Center(child: Text('No attendance data found.', style: TextStyle(color: Colors.grey)));
                              }

                              final meetings = _getDataSourceFromFirestore(attendanceData);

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
                                cellEndPadding: 5,
                                appointmentTextStyle: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                ),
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

            // BOTTOM NAV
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
                    } else {
                      Get.to(() => SettlementsScreen());
                    }
                  });
                },
                backgroundColor: Color(0xFF172739),
              ),
            ),

            // FAB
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
      },
    );
  }

  Widget _buildGlassCard({
    required String title,
    required String status,
    required bool isDone,
    required IconData icon,
    required List<Color> gradient,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 110,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDone
                  ? [Colors.grey.shade400, Colors.grey.shade600]
                  : gradient,
            ),
            border: isDone ? Border.all(color: Colors.green, width: 2) : null,
            boxShadow: [
              BoxShadow(
                  color: isDone ? Colors.green.withOpacity(0.1) : gradient[0].withOpacity(0.3),
                  blurRadius: 15,
                  offset: Offset(0, 8)
              )
            ]
        ),
        child: Stack(
          children: [
            Positioned(
              right: -15, top: -15,
              child: Icon(icon, size: 80, color: Colors.white.withOpacity(0.2)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                            color: isDone ? Colors.black87 : Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold
                        ),
                      ),
                      SizedBox(height: 5),
                      Row(
                        children: [
                          Icon(
                              isDone ? Icons.check_circle : Icons.schedule,
                              color: isDone ? Colors.green : Colors.white70,
                              size: 16
                          ),
                          SizedBox(width: 5),
                          Text(
                            status,
                            style: TextStyle(
                                color: isDone ? Colors.green : Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600
                            ),
                          ),
                        ],
                      )
                    ],
                  ),

                  // Action Arrow
                  Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        color: isDone ? Colors.green.withOpacity(0.1) : Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle
                    ),
                    child: Icon(
                        Icons.arrow_forward_ios,
                        color: isDone ? Colors.green : Colors.white,
                        size: 18
                    ),
                  )
                ],
              ),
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