import 'dart:io';

import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:face_camera/face_camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:whizz_ev/controllers/attendence_controller.dart';
import 'package:whizz_ev/screens/daily_updatedashboard.dart';
import 'package:whizz_ev/constants.dart'; // <-- 1. ADDED THIS IMPORT FOR 'firebaseAuth'


class FaceCameraScreen extends StatefulWidget {
  const FaceCameraScreen({super.key});

  @override
  State<FaceCameraScreen> createState() => _FaceCameraScreenState();
}
class _FaceCameraScreenState extends State<FaceCameraScreen> {
  final AttendanceController imageController =
  Get.put(AttendanceController());

  // --- 2. MOVED 'onCapture' AND 'onFaceDetected' INTO THE CONTROLLER ---
  late final FaceCameraController _controller = FaceCameraController(
    autoCapture: true, // autoCapture is set here
    defaultCameraLens: CameraLens.front, // defaultCameraLens is set here
    onCapture: (File? image) {
      setState(() => _capturedImage = image);
    },
    onFaceDetected: (Face? face) {
      //Do something
    },
  );
  // --- END OF FIX ---

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }
  File? _capturedImage;

  // --- 3. FIXED THE 'name' AND 'accessLevel' ERRORS ---
  Future<String> upload(File file) async {
    try {
      // 'name' is now defined using the logged-in user's phone number
      final String name = firebaseAuth.currentUser!.phoneNumber.toString();
      final key ='$name/${DateTime.now().toString()}';
      Map<String, String> metadata = <String, String>{};
      metadata['name'] = 'filename';
      metadata['desc'] = 'A test file';

      // FIX 1: 'accessLevel' parameter was removed.
      StorageUploadFileOptions options = StorageUploadFileOptions(
          metadata: metadata);

      // FIX 2: We add 'public/' to the key to specify the access level.
      final storagePath = StoragePath.fromString('public/$key');

      final result = await Amplify.Storage.uploadFile(
        localFile: AWSFile.fromPath(file.path),

        // FIX 3: Renamed 'key:' to 'path:'.
        path: storagePath,

        options: options,
        onProgress: (progress) {
          safePrint('Fraction completed: ${progress.fractionCompleted}');
        },
      ).result;

      // FIX 4: Renamed 'key' to 'path'
      safePrint('Successfully uploaded file: ${result.uploadedItem.path}');
      return result.uploadedItem.path;

    } catch (e) {
      safePrint('Upload Error: $e'); // Added print for easier debugging
      return 'link';
    }
  }
  // --- END OF FIX ---

  @override
  Widget build(BuildContext context) {
    return  Scaffold(
        appBar: AppBar(
          elevation: 0,
          centerTitle: true,
          backgroundColor: Colors.transparent,
          leading: GestureDetector(
              onTap: () {
                setState(() {
                  Get.back();
                });
              },
              child: Icon(
                Icons.arrow_back_ios,
                color: Colors.black,
              )
          ),
          title: const Text('Mark Attendance',style: TextStyle(
              color: Colors.black
          ),),
        ),
        body: Builder(builder: (context) {
          if (_capturedImage != null) {
            return Center(
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Image.file(
                    _capturedImage!,
                    width: double.maxFinite,
                    fit: BoxFit.fitWidth,
                  ),
                  ElevatedButton(
                      onPressed: () async {
                        String url= await upload(_capturedImage!);
                        // print(url);
                        // Get.to(()=>Prac(url: url));

                        imageController.uploadAndStoreImage(_capturedImage!,url);
                        Get.snackbar(
                            "Attendance", "Morning attendance marked",
                            snackPosition: SnackPosition.TOP);
                        Get.offAll(()=>DailyUpdateScreen());

                        setState(() => _capturedImage = null);
                      },
                      child: const Text(
                        'Mark Attendance',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.black,
                            fontSize: 14, fontWeight: FontWeight.w700),
                      )
                  )
                ],
              ),
            );
          }
          // --- 4. REMOVED THE INVALID PARAMETERS ---
          return SmartFaceCamera(
              controller: _controller, // Added the required controller
              showFlashControl: false,
              indicatorShape: IndicatorShape.circle,
              // onCapture: ... (MOVED TO CONTROLLER)
              // onFaceDetected: ... (MOVED TO CONTROLLER)
              messageBuilder: (context, face) {
                if (face == null) {
                  return _message('Place your face in the camera');
                }
                if (!face.wellPositioned) {
                  return _message('Center your face in the square');
                }
                return const SizedBox.shrink();
              });
          // --- END OF FIX ---
        }));
  }
  Widget _message(String msg) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 55, vertical: 15),
    child: Text(msg,
        textAlign: TextAlign.center,
        style: const TextStyle(
            fontSize: 14, height: 1.5, fontWeight: FontWeight.w700)),
  );

  // --- 5. ADDED DISPOSE METHOD FOR THE CONTROLLER ---
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
// --- END OF FIX ---
}