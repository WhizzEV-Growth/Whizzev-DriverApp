import 'dart:async';
import 'dart:io';
import 'dart:ui'; // Required for ImageFilter

import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:amplify_storage_s3/amplify_storage_s3.dart';
import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:whizz_ev/controllers/dataControllers.dart';
import 'package:whizz_ev/model/drivingLicence.dart';
import 'package:whizz_ev/model/panCard.dart';
import 'package:whizz_ev/model/riderAadhar.dart';
import 'package:whizz_ev/model/riderBank.dart';
import 'package:whizz_ev/screens/homepage.dart';
import 'package:whizz_ev/screens/pdf_viewer.dart';
import 'package:whizz_ev/screens/qr_view.dart';
import 'package:whizz_ev/screens/settlement_screen.dart';

class KycScreen extends StatefulWidget {
  const KycScreen({super.key});

  @override
  State<KycScreen> createState() => _KycScreenState();
}

class _KycScreenState extends State<KycScreen> {
  final _dataController = Get.put(DataController());
  String remotePDFpath = "";
  String? aadharlink;
  final TextEditingController aadharCardNoController = TextEditingController();
  final TextEditingController panCardNoController = TextEditingController();
  final TextEditingController accountNoController = TextEditingController();
  final TextEditingController bankNameController = TextEditingController();
  final TextEditingController ifscCodeController = TextEditingController();
  final TextEditingController drivingCardNoController = TextEditingController();

  List<IconData> iconList = [
    Icons.dashboard_rounded,
    Icons.account_balance_wallet_rounded,
  ];
  List<String> iconname = ["Home", "Settlements"];
  int _bottomNavIndex = 0;

  String? panlink;
  String? drivinglink;
  bool isLoading1 = false;
  bool isLoading2 = false;
  bool isLoading3 = false;
  bool isLoading4 = false;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> _fetchFirstAadharInfo() async {
    AadharCardDetailsModel? firstRiderAadharInfo = await _dataController.getAadharDetailsInfo();
    if (firstRiderAadharInfo != null) {
      aadharCardNoController.text = firstRiderAadharInfo.externalid.toString();
      aadharlink = firstRiderAadharInfo.aadharcardimage;
    }
  }

  Future<void> _fetchFirstPANInfo() async {
    PanCardDetailsModel? firstRiderPANInfo = await _dataController.getPanCardDetailsInfo();
    if (firstRiderPANInfo != null) {
      panCardNoController.text = firstRiderPANInfo.pancardnumber;
      panlink = firstRiderPANInfo.pancardimage;
    }
  }

  Future<void> _fetchFirstRiderBankInfo() async {
    RidersBankDetailsModel? firstRiderBankInfo = await _dataController.getRiderBankInfo();
    if (firstRiderBankInfo != null) {
      accountNoController.text = firstRiderBankInfo.accountnumber.toString();
      bankNameController.text = firstRiderBankInfo.bankname;
      ifscCodeController.text = firstRiderBankInfo.ifsccode;
    }
  }

  Future<void> _fetchFirstDrivingInfo() async {
    DrivingLicenseDetailsModel? firstRiderDrivingInfo = await _dataController.getDrivingDetailsInfo();
    if (firstRiderDrivingInfo != null) {
      drivingCardNoController.text = firstRiderDrivingInfo.drivinglicensenum.toString();
      drivinglink = firstRiderDrivingInfo.drivinglicenseimage;
    }
  }

  Future<String> fetchData() async {
    setState(() {
      isLoading1 = true;
    });

    await _fetchFirstAadharInfo();
    await _fetchFirstPANInfo();
    await _fetchFirstRiderBankInfo();
    await _fetchFirstDrivingInfo();

    setState(() {
      isLoading1 = false;
    });
    return "Data fetched successfully";
  }

  @override
  Widget build(BuildContext context) {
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
          "KYC Verification".tr,
          style: TextStyle(color: Color(0xFF172739), fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),

      body: isLoading1
          ? Center(child: CircularProgressIndicator())
          : Stack(
        children: [
          // --- BACKGROUND ---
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

          // --- CONTENT ---
          SingleChildScrollView(
            padding: EdgeInsets.only(top: 100, left: 20, right: 20, bottom: 120),
            child: Column(
              // *** FIX: Changed from start to stretch to force full width ***
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text("Your Documents", style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold, fontSize: 16)),
                SizedBox(height: 15),

                // --- SECTION 1: IDENTITY ---
                _buildGlassSection(
                    title: "Identity Proof",
                    children: [
                      _buildFieldWithView(
                          label: "Aadhar Card Number",
                          controller: aadharCardNoController,
                          isLoading: isLoading2,
                          onViewTap: () async {
                            if(aadharlink == null) return;
                            setState(() => isLoading2 = true);
                            await _handleFileDownload(aadharlink!);
                            setState(() => isLoading2 = false);
                          }
                      ),
                      Divider(height: 30, color: Colors.grey[200]),
                      _buildFieldWithView(
                          label: "PAN Card Number",
                          controller: panCardNoController,
                          isLoading: isLoading3,
                          onViewTap: () async {
                            if(panlink == null) return;
                            setState(() => isLoading3 = true);
                            await _handleFileDownload(panlink!);
                            setState(() => isLoading3 = false);
                          }
                      ),
                    ]
                ),

                SizedBox(height: 25),
                Text("Bank Details", style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold, fontSize: 16)),
                SizedBox(height: 15),

                // --- SECTION 2: BANK ---
                _buildGlassSection(
                    title: "Bank Information",
                    children: [
                      _buildSimpleField("Bank Name", bankNameController),
                      SizedBox(height: 15),
                      _buildSimpleField("Account Number", accountNoController),
                      SizedBox(height: 15),
                      _buildSimpleField("IFSC Code", ifscCodeController),
                    ]
                ),

                SizedBox(height: 25),
                Text("Licenses", style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold, fontSize: 16)),
                SizedBox(height: 15),

                // --- SECTION 3: LICENSE ---
                _buildGlassSection(
                    title: "Driving License",
                    children: [
                      _buildFieldWithView(
                          label: "License Number",
                          controller: drivingCardNoController,
                          isLoading: isLoading4,
                          onViewTap: () async {
                            if(drivinglink == null) return;
                            setState(() => isLoading4 = true);
                            await _handleFileDownload(drivinglink!);
                            setState(() => isLoading4 = false);
                          }
                      ),
                    ]
                ),
              ],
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
                      iconname[index].tr,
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
              if(index == 0){
                Get.to(() => HomePage());
              } else {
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
          gradient: LinearGradient(colors: [Color(0xFF4B72FC), Color(0xFF2E5BFF)]),
          boxShadow: [BoxShadow(color: Color(0xFF4B72FC).withOpacity(0.4), blurRadius: 15, offset: Offset(0, 8))],
        ),
        child: FloatingActionButton(
          backgroundColor: Colors.transparent,
          elevation: 0,
          onPressed: () {
            Get.to(QRViewExample());
          },
          child: Icon(Icons.qr_code_scanner_rounded, size: 30),
        ),
      ),
    );
  }

  // --- Helper Methods ---

  Widget _buildGlassSection({required String title, required List<Widget> children}) {
    return Container(
      width: double.infinity, // Ensure full width
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.85),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 20, offset: Offset(0, 10))]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildSimpleField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12, fontWeight: FontWeight.bold)),
        SizedBox(height: 5),
        // *** FIX: Added width: double.infinity to ensure background fills width ***
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          decoration: BoxDecoration(
              color: Color(0xFFF2F6FF),
              borderRadius: BorderRadius.circular(10)
          ),
          child: Text(
            controller.text.isEmpty ? "N/A" : controller.text,
            style: TextStyle(color: Color(0xFF172739), fontWeight: FontWeight.bold, fontSize: 16),
          ),
        )
      ],
    );
  }

  Widget _buildFieldWithView({
    required String label,
    required TextEditingController controller,
    required bool isLoading,
    required VoidCallback onViewTap,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12, fontWeight: FontWeight.bold)),
              SizedBox(height: 5),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                decoration: BoxDecoration(
                    color: Color(0xFFF2F6FF),
                    borderRadius: BorderRadius.circular(10)
                ),
                child: Text(
                  controller.text.isEmpty ? "N/A" : controller.text,
                  style: TextStyle(color: Color(0xFF172739), fontWeight: FontWeight.bold, fontSize: 16),
                  overflow: TextOverflow.ellipsis,
                ),
              )
            ],
          ),
        ),
        SizedBox(width: 10),
        GestureDetector(
          onTap: onViewTap,
          child: Container(
            height: 48, width: 48,
            decoration: BoxDecoration(
                color: Color(0xFF4B72FC),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Color(0xFF4B72FC).withOpacity(0.3), blurRadius: 8, offset: Offset(0, 4))]
            ),
            child: isLoading
                ? Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Icon(Icons.visibility_outlined, color: Colors.white),
          ),
        )
      ],
    );
  }

  Future<void> _handleFileDownload(String link) async {
    await createFileOfPdfUrl(link).then((f) {
      setState(() {
        remotePDFpath = f.path;
      });
    });
    await Get.to(() => PDFScreen(path: remotePDFpath));
    remotePDFpath = '';
  }

  Future<File> createFileOfPdfUrl(String link) async {
    Completer<File> completer = Completer();
    try {
      StorageGetUrlOptions options1 = StorageGetUrlOptions(
        pluginOptions: S3GetUrlPluginOptions(
          expiresIn: const Duration(days: 1),
        ),
      );

      final result1 = await Amplify.Storage.getUrl(
          path: StoragePath.fromString(link),
          options: options1
      ).result;

      final url = result1.url.toString();
      final uniqueId = UniqueKey().toString();
      final filename = "$uniqueId.pdf";
      var request = await HttpClient().getUrl(Uri.parse(url));
      var response = await request.close();
      var bytes = await consolidateHttpClientResponseBytes(response);
      var dir = await getApplicationDocumentsDirectory();
      File file = File("${dir.path}/$filename");
      await file.writeAsBytes(bytes, flush: true);
      completer.complete(file);
    } catch (e) {
      throw Exception('Error parsing asset file!$e');
    }
    return completer.future;
  }
}