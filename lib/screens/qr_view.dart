import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:http/http.dart' as http;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';
import 'package:whizz_ev/widgets/button.dart';

class QRViewExample extends StatefulWidget {
  const QRViewExample({super.key});

  @override
  State<StatefulWidget> createState() => _QRViewExampleState();
}

class _QRViewExampleState extends State<QRViewExample> {
  final TextEditingController deviceImeiController =TextEditingController();
  final TextEditingController companyCodeController =TextEditingController();
  Barcode? result;
  QRViewController? controller;
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');

  // In order to get hot reload to work we need to pause the camera if the platform
  // is android, or resume the camera if the platform is iOS.
  @override
  void reassemble() {
    super.reassemble();
    if (Platform.isAndroid) {
      controller!.pauseCamera();
    }
    controller!.resumeCamera();
  }

  @override
  Widget build(BuildContext context) {
    final inputBorder = OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: Divider.createBorderSide(context));
    return Scaffold(
      body: Column(
        children: [
          Expanded(flex: 2, child: _buildQrView(context)),
          Expanded(
            flex: 1,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
               Text("OR enter Vechile Code",style: TextStyle(
                 fontSize: 15
               ),),
                SizedBox(
                  width: MediaQuery.of(context).size.width*0.8,
                  child: TextField(
                    controller: deviceImeiController,
                    decoration: InputDecoration(
                      hintText: "Device Imei",
                      border: inputBorder,
                      focusedBorder: inputBorder,
                      enabledBorder: inputBorder,
                      filled: true,
                      contentPadding: const EdgeInsets.all(8),
                    ),
                  ),
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width*0.8,
                  child: TextField(
                    controller: companyCodeController,
                    decoration: InputDecoration(
                      hintText: "Company Code",
                      border: inputBorder,
                      focusedBorder: inputBorder,
                      enabledBorder: inputBorder,
                      filled: true,
                      contentPadding: const EdgeInsets.all(8),
                    ),
                  ),
                ),
                SizedBox(
                    width: MediaQuery.of(context).size.width*0.8,
                    child: MyButton(label: "TURN ON VEHICLE", onTap: () async {
                      callLambdaAPI(deviceImeiController.text,companyCodeController.text);
                      Get.back();
                    }))
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildQrView(BuildContext context) {
    // For this example we check how width or tall the device is and change the scanArea and overlay accordingly.
    var scanArea = (MediaQuery.of(context).size.width < 400 ||
            MediaQuery.of(context).size.height < 400)
        ? 310.0
        : 300.0;
    // To ensure the Scanner view is properly sizes after rotation
    // we need to listen for Flutter SizeChanged notification and update controller
    return Stack(
      children: [
        QRView(
          key: qrKey,
          onQRViewCreated: _onQRViewCreated,
          overlay: QrScannerOverlayShape(
            borderColor: Colors.white,
            borderRadius: 10,
            borderLength: 30,
            borderWidth: 10,
            cutOutSize: scanArea,
          ),
          onPermissionSet: (ctrl, p) => _onPermissionSet(context, ctrl, p),
        ),
        Positioned(
            top: 46, // Adjust the value to position the button as desired
            left: 20, // Adjust the value to position the button as desired
            child: GestureDetector(
              onTap: () {
                Get.back();
              },
              child: Container(
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(17)),
                height: 50,
                width: 50,
                child: Icon(Icons.arrow_back_ios),
              ),
            )),
        Positioned(
            top: 46, // Adjust the value to position the button as desired
            right: 20, // Adjust the value to position the button as desired
            child: GestureDetector(
              onTap: () {
                controller?.toggleFlash();
                print(controller?.getFlashStatus());
                setState(() {});
              },
              child: Container(
                  decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.white, width: 1)),
                  height: 50,
                  width: 50,
                  child: FutureBuilder(
                    future: controller?.getFlashStatus(),
                    builder: (context, snapshot) {
                      return Icon(
                        snapshot.data.toString() == 'true'
                            ? Icons.flash_on
                            : Icons.flash_off,
                        color: Colors.grey,
                      );
                    },
                  )),
            )),
      ],
    );
  }

  void _onQRViewCreated(QRViewController controller) {
    setState(() {
      this.controller = controller;
    });
    controller.scannedDataStream.listen((scanData) {

      setState(() async {
        result = scanData;
        print(' result data ${result!.code}');

        Map<String, dynamic> jsonMap = json.decode('${result!.code}');
        print(jsonMap); // This will print the JSON object as a Dart map.
        // Accessing specific values from the JSON object:
        String imei = jsonMap['device_imei'].toString();
        String companyCode = jsonMap['companyCode'].toString();
        callLambdaAPI(imei,companyCode);
        print('IMEI: $imei');
        print('Company Code: $companyCode');
        print('result datatype ${result!.code.runtimeType}');
        Get.back();
      });
    });
  }
  Future<void> callLambdaAPI(String deviceImei,String companyCode) async {
    final String apiUrl =
        'https://mw3o0j6n8j.execute-api.ap-south-1.amazonaws.com/v1/vehicle-resume-api';

    // Define the request body as a JSON object
    final Map<String, dynamic> requestBody = {
      "device_imei": deviceImei,
      "companyCode": companyCode
    };

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        if (response.body == "null") {
          // Response body is null, indicating an issue with the API response
          print('API Response is null');
          Get.snackbar("Error","Please fill Correct details",titleText: Text("Error",style: TextStyle(
              color: Colors.red
          ),), messageText: Text("Please fill Correct details",style: TextStyle(
              color: Colors.red
          ),),backgroundColor: Colors.white);
        }else {
          // Parse and process the response JSON
          final jsonResponse = json.decode(response.body);
          print('API Response: $jsonResponse');

          if (jsonResponse != null && jsonResponse is Map && jsonResponse.containsKey('error') && jsonResponse['error'] == 'Second API request failed') {
            // Show error Snackbar for the specified error message
            print('API Response contains error message: Second API request failed');
            Get.snackbar(
              "Error",
              "Incorrect Device Imei",
              titleText: Text(
                "Error",
                style: TextStyle(
                  color: Colors.red,
                ),
              ),
              messageText: Text(
                "Incorrect Device Imei",
                style: TextStyle(
                  color: Colors.red,
                ),
              ),
              backgroundColor: Colors.white,
            );
          }else if (jsonResponse != null && jsonResponse is Map && jsonResponse.containsKey('error') && jsonResponse['error'] == 'API request failed') {
            Get.snackbar(
              "Error",
              "Incorrect Device Imei",
              titleText: Text(
                "Error",
                style: TextStyle(
                  color: Colors.red,
                ),
              ),
              messageText: Text(
                "Incorrect Device Imei",
                style: TextStyle(
                  color: Colors.red,
                ),
              ),
              backgroundColor: Colors.white,
            );
          }else{
            Get.snackbar("Success","Vechile Start Sucessfully",titleText: Text("Success",style: TextStyle(
                color: Colors.green
            ),), messageText: Text("Vechile Start Sucessfully",style: TextStyle(
                color: Colors.green
            ),),backgroundColor: Colors.white);
          }

          // Continue with other processing as needed
        }
        // Request was successful
        print('API Response: ${response.body}');

      } else {
        // Request failed with an error status code
        print('API Request failed with status code ${response.statusCode}');
        print('Response Body: ${response.body}');
        Get.snackbar("Error","Please fill Correct details",titleText: Text("Error",style: TextStyle(
            color: Colors.red
        ),), messageText: Text("Please fill Correct details",style: TextStyle(
            color: Colors.red
        ),),backgroundColor: Colors.white);
      }
    } catch (e) {
      // An error occurred while making the request
      print('API Request Error: $e');
    }
  }


  void _onPermissionSet(BuildContext context, QRViewController ctrl, bool p) {
    log('${DateTime.now().toIso8601String()}_onPermissionSet $p');
    if (!p) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('no Permission')),
      );
    }
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }
}
