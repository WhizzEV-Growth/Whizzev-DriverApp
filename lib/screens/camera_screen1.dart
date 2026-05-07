import 'dart:io';

import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:face_camera/face_camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:whizz_ev/controllers/attendence_controller.dart';
import 'package:whizz_ev/screens/update_dailytaskscreen.dart';
// Note: 'amplify_storage_s3.dart' was imported twice, removed one.


class FaceCameraScreen1 extends StatefulWidget {
  const FaceCameraScreen1({super.key});

  @override
  State<FaceCameraScreen1> createState() => _FaceCameraScreen1State();
}
class _FaceCameraScreen1State extends State<FaceCameraScreen1> {
  final AttendanceController imageController =
  Get.put(AttendanceController());

  // --- 1. MOVED 'onCapture' AND 'onFaceDetected' INTO THE CONTROLLER ---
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
  Future<String> upload(File file) async {
    try {

// Uploading the file with options

      final key =DateTime.now().toString();
      Map<String, String> metadata = <String, String>{};
      metadata['name'] = 'filename';
      metadata['desc'] = 'A test file';

      // --- 2. FIXED AMPLIFY UPLOAD OPTIONS ---
      // FIX A: Renamed 'S3UploadFileOptions'
      // FIX B: Removed invalid 'accessLevel' parameter
      StorageUploadFileOptions options = StorageUploadFileOptions(
          metadata: metadata);

      // FIX C: We add 'public/' to the key to specify the access level.
      final storagePath = StoragePath.fromString('public/$key');

      final result = await Amplify.Storage.uploadFile(
        localFile: AWSFile.fromPath(file.path),

        // FIX D: Renamed 'key:' to 'path:'.
        path: storagePath,

        // 'options' variable from above is passed here
        options: options,

        onProgress: (progress) {
          safePrint('Fraction completed: ${progress.fractionCompleted}');
        },
      ).result;
      safePrint('Successfully uploaded file: ${result.uploadedItem.path}');

      // This part was already correct!
      final result1 = await Amplify.Storage.getUrl(path: storagePath).result;
      final url = result1.url.toString();
      return url;
    } catch (e) {
      print('UploadFile Err: $e');
      return 'link';
    }
  }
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
          title: const Text('FaceCamera example app',style: TextStyle(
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

                        imageController.uploadAndStoreImage1(_capturedImage!,url);
                        Get.snackbar(
                            "Attendance", "Evening attendance marked",
                            snackPosition: SnackPosition.TOP);
                        Get.offAll(()=>UpdateDailytask());
                        setState(() => _capturedImage = null);
                      },
                      child: const Text(
                        'Mark Attendance',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.black, // Added color to match previous file
                            fontSize: 14, fontWeight: FontWeight.w700),
                      ))
                ],
              ),
            );
          }
          // --- 3. APPLIED THE CONTROLLER FIX ---
          return SmartFaceCamera(
              controller: _controller, // Added the required controller
              showFlashControl: false,
              indicatorShape: IndicatorShape.circle,
              // onCapture: ... (MOVED TO CONTROLLER)
              // onFaceDetected: ... (MOVED TO CONTROLLER)
              // autoCapture: ... (MOVED TO CONTROLLER)
              // defaultCameraLens: ... (MOVED TO CONTROLLER)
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
            fontSize: 14, height: 1.5, fontWeight: FontWeight.w400)),
  );

  // --- 4. ADDED DISPOSE METHOD FOR THE CONTROLLER ---
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
// --- END OF FIX ---
}