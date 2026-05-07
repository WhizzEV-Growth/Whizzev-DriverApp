import 'dart:io';
import 'dart:async';
import 'dart:ui'; // Required for ImageFilter

import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:whizz_ev/controllers/firestore_methods.dart';
import 'package:whizz_ev/screens/camera_screen3.dart';
import 'package:whizz_ev/screens/homepage.dart';
import 'package:whizz_ev/screens/qr_view.dart';
import 'package:whizz_ev/screens/settlement_screen.dart';
import 'package:whizz_ev/widgets/button.dart';

class EditProfile extends StatefulWidget {
  const EditProfile({super.key});

  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
  final ImagePicker picker = ImagePicker();
  bool isLoading1 = false;
  String? link;
  final NotificationController _addData = Get.put(NotificationController());
  File? image;
  TextEditingController name = TextEditingController();

  // Robust Fallback URL
  final String defaultProfileUrl = 'https://firebasestorage.googleapis.com/v0/b/councellingapp-10dca.appspot.com/o/profilePics%2Fimg_15.png?alt=media&token=9fe48619-dea3-4d06-8d96-f75cf584abaf';

  Future _getImageFromGallery() async {
    Get.back();
    try {
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      if (image == null) return;
      final imageTemp = File(image.path);
      setState(() => isLoading1 = true); // Show loading while uploading
      link = await upload(imageTemp);
      setState(() {
        this.image = imageTemp;
        isLoading1 = false;
      });
    } on PlatformException catch (e) {
      print('Failed to pick image: $e');
      setState(() => isLoading1 = false);
    }
  }

  List<CameraDescription> cameras = [];

  Future<void> _initializeCamera() async {
    cameras = await availableCameras();
  }

  Future<void> _getImageFromCamera() async {
    Get.back();

    if (cameras.isEmpty) {
      await _initializeCamera();
    }

    final result = await Get.to(() => CameraScreen3(camera: cameras[0]));

    try {
      if (result != null) {
        final imageTemp = File(result);
        setState(() => isLoading1 = true);
        link = await upload(imageTemp);

        setState(() {
          image = imageTemp;
          isLoading1 = false;
        });
      }
    } catch (e) {
      print('Failed to take picture: $e');
      setState(() => isLoading1 = false);
    }
  }

  Future<String> upload(File file) async {
    try {
      final key = 'profileimage/${DateTime.now().toString()}';
      Map<String, String> metadata = <String, String>{};
      metadata['name'] = 'filename';
      metadata['desc'] = 'A test file';

      StorageUploadFileOptions options = StorageUploadFileOptions(metadata: metadata);
      final storagePath = StoragePath.fromString('public/$key');

      final result = await Amplify.Storage.uploadFile(
        localFile: AWSFile.fromPath(file.path),
        path: storagePath,
        options: options,
        onProgress: (progress) {
          safePrint('Fraction completed: ${progress.fractionCompleted}');
        },
      ).result;

      safePrint('Successfully uploaded file: ${result.uploadedItem.path}');
      return result.uploadedItem.path;

    } catch (e) {
      print('UploadFile Err: $e');
      return 'link';
    }
  }

  void _showBottomSheet() {
    showModalBottomSheet(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        backgroundColor: Colors.white,
        context: context,
        builder: (context) {
          return Container(
            padding: EdgeInsets.all(20),
            height: 200,
            child: Column(
              children: [
                Container(
                  height: 5,
                  width: 50,
                  decoration: BoxDecoration(
                      color: Colors.grey[300], borderRadius: BorderRadius.circular(5)),
                ),
                SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildPickerOption(Icons.camera_alt, "Camera", () => _getImageFromCamera()),
                    _buildPickerOption(Icons.photo_library, "Gallery", () => _getImageFromGallery()),
                  ],
                )
              ],
            ),
          );
        });
  }

  Widget _buildPickerOption(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            height: 60,
            width: 60,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFF2F6FF),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)]
            ),
            child: Icon(icon, color: Color(0xFF4B72FC), size: 30),
          ),
          SizedBox(height: 10),
          Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF172739)))
        ],
      ),
    );
  }

  // Icons for Bottom Nav
  List<IconData> iconList = [
    Icons.dashboard_rounded,
    Icons.account_balance_wallet_rounded,
  ];
  List<String> iconname = ["Home", "Settlements"];
  int _bottomNavIndex = 0;

  @override
  Widget build(BuildContext context) {
    // _addData.fetchProfileData(); // This might cause rebuild loops if called directly in build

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
          "Edit Profile".tr,
          style: TextStyle(color: Color(0xFF172739), fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),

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
          isLoading1
              ? Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
            child: Container(
              margin: EdgeInsets.only(top: 120, left: 20, right: 20, bottom: 100),
              child: Column(
                children: [
                  // GLASS CARD
                  Container(
                    padding: EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                    decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.85),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [
                          BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 20, offset: Offset(0, 10))
                        ]
                    ),
                    child: Column(
                      children: [
                        // PROFILE PICTURE
                        GestureDetector(
                          onTap: _showBottomSheet,
                          child: Stack(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Color(0xFF4B72FC), width: 3),
                                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)]
                                ),
                                child: CircleAvatar(
                                  radius: 65,
                                  backgroundColor: Colors.white,
                                  child: ClipOval(
                                    child: SizedBox(
                                      width: 130, height: 130,
                                      child: (image != null)
                                          ? Image.file(image!, fit: BoxFit.cover)
                                          : Obx(() => CachedNetworkImage(
                                        imageUrl: _addData.profilepic.value != null && _addData.profilepic.value!.isNotEmpty
                                            ? _addData.profilepic.value!
                                            : defaultProfileUrl,
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) => CircularProgressIndicator(),
                                        errorWidget: (context, url, error) => Image.network(defaultProfileUrl, fit: BoxFit.cover),
                                      )),
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 0, right: 5,
                                child: Container(
                                  padding: EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                      color: Color(0xFF4B72FC),
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.white, width: 2)
                                  ),
                                  child: Icon(Icons.camera_alt, color: Colors.white, size: 20),
                                ),
                              )
                            ],
                          ),
                        ),

                        SizedBox(height: 15),
                        Text("Change Photo", style: TextStyle(color: Color(0xFF4B72FC), fontWeight: FontWeight.bold)),

                        SizedBox(height: 40),

                        // NAME INPUT
                        Container(
                          decoration: BoxDecoration(
                            color: Color(0xFFF2F6FF),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Obx(() => TextField(
                            controller: name,
                            style: TextStyle(color: Color(0xFF172739), fontWeight: FontWeight.w600),
                            decoration: InputDecoration(
                              labelText: "Full Name",
                              labelStyle: TextStyle(color: Colors.grey),
                              hintText: _addData.name.value ?? "Enter Name",
                              hintStyle: TextStyle(color: Colors.grey.shade400),
                              prefixIcon: Icon(Icons.person, color: Color(0xFF4B72FC)),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                            ),
                          )),
                        ),

                        SizedBox(height: 30),

                        // SAVE BUTTON
                        SizedBox(
                          width: double.infinity,
                          child: MyButton(
                              label: "Save Changes".tr,
                              onTap: () {
                                // Original Logic preserved
                                if(name.text.isEmpty && link == null && image == null){
                                  // If nothing changed, maybe allow exit or show snackbar
                                  // But sticking to user logic:
                                  if(name.text.isEmpty || link == null) {
                                    // The original logic requires both to be non-null/non-empty to proceed
                                    // which forces an image upload every time. Keeping as is.
                                    Get.snackbar("Action Required", "Please enter name and update photo",
                                        backgroundColor: Colors.white, colorText: Colors.red);
                                  } else {
                                    setState(() { isLoading1 = true; });
                                    _addData.storedata(link!, name.text);
                                    _addData.fetchProfileData();
                                    Get.offAll(() => HomePage());
                                    setState(() { isLoading1 = false; });
                                  }
                                } else if (link != null && name.text.isNotEmpty) {
                                  setState(() { isLoading1 = true; });
                                  _addData.storedata(link!, name.text);
                                  _addData.fetchProfileData();
                                  Get.offAll(() => HomePage());
                                  setState(() { isLoading1 = false; });
                                } else {
                                  Get.snackbar("Incomplete", "Please update both Name and Photo", backgroundColor: Colors.white);
                                }
                              }
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 20),
                  Text(
                    "App Version: V3.5".tr,
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  )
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
              if(index==0){
                Get.to(HomePage());
              } else{
                Get.to(SettlementsScreen());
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
}