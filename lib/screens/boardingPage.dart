import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';
import 'package:whizz_ev/screens/homepage.dart'; // <--- ADD THIS

import 'package:path_provider/path_provider.dart';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:whizz_ev/constants.dart';
import 'package:whizz_ev/controllers/countControllers.dart';
import 'package:whizz_ev/controllers/dataControllers.dart';
import 'package:whizz_ev/controllers/mapController.dart';
import 'package:whizz_ev/controllers/mapController1.dart';
import 'package:whizz_ev/model/drivingLicence.dart';
import 'package:whizz_ev/model/onBoarding.dart';
import 'package:whizz_ev/model/panCard.dart';
import 'package:whizz_ev/model/riderAadhar.dart';
import 'package:whizz_ev/model/riderAddress.dart';
import 'package:whizz_ev/model/riderBank.dart';
import 'package:whizz_ev/model/riderBasicDetails.dart';
import 'package:whizz_ev/widgets/button.dart';
import 'package:whizz_ev/widgets/button1.dart';
import 'package:whizz_ev/widgets/input_field.dart';
import 'package:whizz_ev/screens/digilocker_web_view.dart'; // Import the file created in Step 2
class BoardingPage extends StatefulWidget {
  const BoardingPage({super.key});

  @override
  State<BoardingPage> createState() => _BoardingPageState();
}

class _BoardingPageState extends State<BoardingPage> with SingleTickerProviderStateMixin{
  late TabController _controller;
  int _selectedIndex = 0;
  bool first = false;
  bool isLoading1=false;
  final addressController = Get.put(AddressController());
  final addressController1 = Get.put(AddressController1());
  final _dataController = Get.put(DataController());
  final CountController countController = Get.put(CountController());

  TextEditingController otpController = TextEditingController();
  final TextEditingController firstNameController =TextEditingController();
  final TextEditingController lastNameController =TextEditingController();
  final TextEditingController cityNameController =TextEditingController();
  final TextEditingController  emailController =TextEditingController();
  final TextEditingController mobileNoController =TextEditingController();

  final TextEditingController fatherNameController =TextEditingController();
  final TextEditingController alternateNoController =TextEditingController();
  final TextEditingController alternateContactNoController =TextEditingController();
  final TextEditingController emergencyContactController =TextEditingController();
  final TextEditingController currentAddressController =TextEditingController();
  final TextEditingController currentAddress2Controller =TextEditingController();
  final TextEditingController googleAddressController =TextEditingController();
  final TextEditingController streetAddressController =TextEditingController();
  final TextEditingController cityAddressController =TextEditingController();
  final TextEditingController stateAddressController =TextEditingController();
  final TextEditingController landmarkAddressController =TextEditingController();
  final TextEditingController pincodeAddressController =TextEditingController();
  final TextEditingController permanentAddressController =TextEditingController();
  final TextEditingController permanentAddress1Controller =TextEditingController();
  final TextEditingController googleAddress1Controller =TextEditingController();
  final TextEditingController streetAddress1Controller =TextEditingController();
  final TextEditingController cityAddress1Controller =TextEditingController();
  final TextEditingController stateAddress1Controller =TextEditingController();
  final TextEditingController landmarkAddress1Controller =TextEditingController();
  final TextEditingController pincodeAddress1Controller =TextEditingController();
  final TextEditingController aadharCardNameController =TextEditingController();
  final TextEditingController aadharCardNoController =TextEditingController();
  final TextEditingController panCardNameController =TextEditingController();
  final TextEditingController panCardNoController =TextEditingController();
  final TextEditingController drivingCardNameController =TextEditingController();
  final TextEditingController drivingCardNoController =TextEditingController();
  final TextEditingController accountHolderNameController =TextEditingController();
  final TextEditingController accountNoController =TextEditingController();
  final TextEditingController bankNameController =TextEditingController();
  final TextEditingController ifscCodeController =TextEditingController();
  final TextEditingController bankBranchNameController =TextEditingController();


  DateTime? _selecteddob;
  DateTime? _selectedaadhardob;
  DateTime? _selectedpandob;
  DateTime? _selecteddrivingdob;
  DateTime? _selecteddrivingexpiredob;
  String aadharcardStatus = 'pending';
  String pancardStatus = 'pending';
  String drivinglicenceStatus = 'pending';
  String bankverifyStatus = 'pending';
  String? aadharname;
  String? dob;
  String? panname;
  String? dlname;
  String? dlnum;
  String? dldob;
  String? dldoe;
  String? accountholdername;
  String? bankname;
  String hubUid="";
  String? branchname;
  String? aadharlink;
  FilePickerResult? aadharCardresult;
  String? aadharCardName;
  PlatformFile? aadharCardpickedFile;
  String? panlink;
  FilePickerResult? panCardresult;
  String? panCardName;
  PlatformFile? panCardpickedFile;
  String? drivinglink;
  FilePickerResult? drivingCardresult;
  String? drivingCardName;
  String? clientid;
  PlatformFile? drivingCardpickedFile;
  String? bankProoflink;
  FilePickerResult? bankProofresult;
  String? bankProofName;
  PlatformFile? bankProofpickedFile;
  List<String> items = ["Select Brand"];
  String? brandDropDown;
  List<String> items1 = ["Select Hub"];
  String? hubDropDown;
  List<String> items2 = ["Select Store"];
  String? storeDropDown;
  List<String> items3 = ["Select Team Leader"];
  String? teamLeaderDropDown;
  List<String> items4 = ['Select Gender','Male','Female','Others'];
  String? genderDropDown;
  List<String> items5 = ['Select Nationality','Indian','Others'];
  String? nationalityDropDown;
  // List<String> items6 = ["Select Vendor"];
  // String? vendorDropDown;
  bool isLoading = false;
  bool ispan=false;
  bool isbank=false;
  bool isaadhar=false;
  bool isDL=false;

  final List locale=[
    {
    'name':'ENGLISH','locale':Locale('en','US')
    },
    {
      'name':'हिंदी','locale':Locale('hi','IN')
    }
  ];
  void updatelanguage(Locale locale){
    Get.back();
    Get.updateLocale(locale);
  }

  final String DIGIBOOST_INIT_ENDPOINT =
      'https://digiboostinit-mtev7altjq-el.a.run.app';
  final String DOWNLOAD_AADHAAR_URL =
      'https://downloadaadhaarv2-mtev7altjq-el.a.run.app';
  final String FALLBACK_SDK_URL = 'https://digilocker-sdk.notbot.in/';

  // Safe Snackbar helper
  // --- DIGILOCKER LOGIC

  // Safe Snackbar helper to avoid "No Overlay" crashes
  void _showSnackbar(String title, String message, {Color? color}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
            Text(message),
          ],
        ),
        backgroundColor: color ?? Colors.red,
        duration: Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // 1. Initialize DigiLocker Flow
  Future<void> startDigilockerFlow() async {
    setState(() => isLoading1 = true);
    try {
      final String initUrl = '$DIGIBOOST_INIT_ENDPOINT?force=true';
      print("Calling Init URL: $initUrl");

      final response = await http.get(Uri.parse(initUrl)).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw Exception("Connection timed out. Check internet.");
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final data = body['data'] ?? body;

        String? redirectUrl = data['url'];

        // --- TOKEN FALLBACK LOGIC ---
        // If URL is missing, check for token and construct fallback URL
        if (redirectUrl == null) {
          String? token = data['token'] ?? body['token'];
          if (token != null) {
            // FIX: Changed gateway=sandbox to gateway=production
            redirectUrl = '$FALLBACK_SDK_URL?gateway=production&type=digilocker&token=$token&auth_type=web';
            print("Using Fallback URL with Token: $redirectUrl");
          }
        }
        // -----------------------------

        if (redirectUrl != null && redirectUrl.isNotEmpty) {
          print("Opening WebView: $redirectUrl");

          // WAIT for the result from the WebView
          final clientId = await Get.to(() => DigiLockerWebView(url: redirectUrl!));

          if (clientId != null && clientId is String) {
            print("Received Client ID: $clientId. Fetching data...");
            await handleDigilockerClientId(clientId);
          } else {
            _showSnackbar("Cancelled", "Verification incomplete", color: Colors.orange);
          }
        } else {
          _showSnackbar("Error", "No redirect URL received");
        }
      } else {
        _showSnackbar("Error", "Init API failed: ${response.statusCode}");
      }
    } catch (e) {
      print("Digilocker Init Error: $e");
      String msg = e.toString().replaceAll('Exception: ', '');
      _showSnackbar("Connection Error", msg);
    } finally {
      if (mounted) setState(() => isLoading1 = false);
    }
  }

  // 2. Poll Backend for Data
  Future<void> handleDigilockerClientId(String clientId) async {
    setState(() => isLoading1 = true);
    int attempts = 0;
    bool success = false;
    int maxAttempts = 40;

    // FIX: Removed '?base=sandbox'. The backend defaults to Production first.
    final String downloadUrl = '$DOWNLOAD_AADHAAR_URL/$clientId';
    print("Polling Data URL: $downloadUrl");

    while (attempts < maxAttempts && !success) {
      try {
        await Future.delayed(Duration(milliseconds: 1500));
        final response = await http.get(Uri.parse(downloadUrl));
        print("Poll #$attempts Status: ${response.statusCode}");

        if (response.statusCode == 200) {
          final body = json.decode(response.body);

          bool isSuccess = body['success'] == true ||
              body['status'] == 'success' ||
              body['status_code'] == 200;

          final data = body['data'] ?? body;

          if (isSuccess || (data != null && data['aadhaar_xml_data'] != null)) {
            final aadhaarDetails = data['aadhaar_xml_data'] ?? data;

            if (aadhaarDetails != null) {
              success = true;
              await _populateAndSaveAadharData(aadhaarDetails);
              break;
            }
          }
        }
        else if (response.statusCode == 422) {
          final body = json.decode(response.body);
          final data = body['data'] ?? body;
          final aadhaarDetails = data['aadhaar_xml_data'] ?? data;

          if (aadhaarDetails != null) {
            await _populateAndSaveAadharData(aadhaarDetails);
            success = true;
            break;
          }
        }
        else if (response.statusCode == 401 || response.statusCode == 502) {
          print("Fatal Backend Error: ${response.body}");
          _showSnackbar("Server Error", "Backend authentication failed. Contact Admin.");
          break;
        }
      } catch (e) {
        print("Polling error: $e");
      }
      attempts++;
    }

    if (mounted) setState(() => isLoading1 = false);

    if (!success && attempts >= maxAttempts) {
      _showSnackbar("Timeout", "Could not fetch details. Please try again.");
    }
  }

  // 3. Populate & SAVE to Database
  Future<void> _populateAndSaveAadharData(Map<String, dynamic> data) async {
    print("Aadhar Data Received: $data");

    // 1. Fill Text Controllers
    String fullName = data['full_name'] ?? data['name'] ?? '';
    if (fullName.isNotEmpty) aadharCardNameController.text = fullName;

    String dobRaw = data['dob'] ?? '';
    if (dobRaw.isNotEmpty) {
      try {
        if (dobRaw.contains('-')) {
          List<String> parts = dobRaw.split('-');
          if (parts[0].length == 4) {
            _selectedaadhardob = DateTime.parse(dobRaw);
          } else {
            _selectedaadhardob = DateFormat('dd-MM-yyyy').parse(dobRaw);
          }
          _selectedpandob = _selectedaadhardob;
          _selecteddrivingdob = _selectedaadhardob;
        }
      } catch (e) {
        print("Date parsing error: $e");
      }
    }

    String aadharNum = data['masked_aadhaar'] ?? data['aadhaar_number'] ?? '';
    if (aadharNum.isNotEmpty) {
      // Clean non-digits
      aadharCardNoController.text = aadharNum.replaceAll(RegExp(r'\D'), '');
    }

    // 2. Handle Photo (Upload to S3)
    String? photoBase64 = data['profile_image'];
    if (photoBase64 != null && photoBase64.isNotEmpty) {
      await _saveBase64ToTemp(photoBase64); // Wait for upload to finish
    }

    aadharcardStatus = "approved";
    isaadhar = false;

    // 3. SAVE TO DATABASE (Automatic)
    try {
      // Allow saving even if image failed, as long as verified
      String finalLink = aadharlink ?? "verified_digilocker_no_image";

      await _dataController.uploadAadharCardDetails(
          aadharCardNameController.text,
          int.tryParse(aadharCardNoController.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0,
          _selectedaadhardob != null ? DateFormat('yyyy-MM-dd').format(_selectedaadhardob!) : "",
          finalLink,
          aadharcardStatus
      );
      _showSnackbar("Success", "Aadhar Verified & Saved!", color: Colors.green);
    } catch (e) {
      print("Auto-save DB Error: $e");
      _showSnackbar("Error", "Failed to save to database.", color: Colors.red);
    }

    if (mounted) setState(() {});
  }

  // 4. Save Image Helper
  Future<void> _saveBase64ToTemp(String base64String) async {
    try {
      if (base64String.contains(',')) {
        base64String = base64String.split(',').last;
      }

      Uint8List bytes = base64.decode(base64String);
      String dir = (await getApplicationDocumentsDirectory()).path;
      File file = File("$dir/aadhar_digilocker.jpg");
      await file.writeAsBytes(bytes);

      if (mounted) {
        setState(() {
          aadharCardpickedFile = PlatformFile(
              name: "aadhar_digilocker.jpg",
              size: bytes.length,
              bytes: bytes,
              path: file.path
          );
        });

        // Await the upload and set link
        String url = await upload(file, 'aadharCard');
        if (mounted) {
          setState(() {
            aadharlink = url;
            aadharCardName = "Verified via DigiLocker";
          });
        }
      }
    } catch (e) {
      print("Error saving base64 image: $e");
    }
  }
  // --- DIGILOCKER LOGIC END ---




  Future<void> updateShare(String name) async {
    Get.back();
    if(name=='ENGLISH'){
      SharedPreferences prefs = await SharedPreferences.getInstance();
      // bool firstTimeLogin = prefs.getBool('language') ?? true;
      prefs.setBool('language', true);
    }else{
      SharedPreferences prefs = await SharedPreferences.getInstance();
      // bool firstTimeLogin = prefs.getBool('language') ?? true;
      prefs.setBool('language',false);
    }
  }

  // void pickAadharFile() async {
  //   try {
  //     setState(() {
  //       isLoading = true;
  //     });
  //     aadharCardresult = await FilePicker.platform.pickFiles(
  //       type: FileType.custom,
  //       allowedExtensions: ['pdf'],
  //       allowMultiple: false,
  //     );
  //     if (aadharCardresult != null) {
  //       aadharCardName = aadharCardresult!.files.first.name;
  //       aadharCardpickedFile=aadharCardresult!.files.first;
  //       aadharlink= await upload(File(aadharCardpickedFile!.path!),'aadharCard');
  //       // fileToDisplay = File(result!.files.first.toString()); // path for displaying image(use whenever required)
  //     }
  //     setState(() {
  //       isLoading = false;
  //     });
  //   } catch (e) {
  //     log(e.toString());
  //   }
  // }

  dynamic _pickImageError;

  Future<void> pickAadharFile( ImageSource source, {
    required BuildContext context,
  }) async {
    if (context.mounted){
      try {
        setState(() {
          isLoading = true;
        });

        XFile? pickedFile = await ImagePicker().pickImage(
          source: ImageSource.gallery,
          imageQuality: 50,
        );

        if (pickedFile != null) {
          aadharCardName = pickedFile.name;
          aadharCardpickedFile = PlatformFile(
            name: pickedFile.name,
            size: await pickedFile.length(),
            bytes: await pickedFile.readAsBytes(),
          );

          aadharlink = await upload(File(pickedFile.path), 'aadharCard');
          // fileToDisplay = File(pickedFile.path); // path for displaying image(use whenever required)
        }

        setState(() {
          isLoading = false;
        });
      } catch (e) {
        _pickImageError= e;
        log(e.toString());
      }
    }

  }
  Future<String> upload(File file,String name) async {
    try {
      final key ='$name/${DateTime.now().toString()}';
      Map<String, String> metadata = <String, String>{};
      metadata['name'] = 'filename';
      metadata['desc'] = 'A test file';

      // --- FIX 1 ---
      // The 'accessLevel' parameter has been removed.
      // 'S3UploadFileOptions' is renamed to 'StorageUploadFileOptions'.
      StorageUploadFileOptions options = StorageUploadFileOptions(
          metadata: metadata);

      // --- FIX 2 ---
      // We add 'public/' to the key to specify the access level.
      // We also wrap the path string in a 'StoragePath.fromString()' object.
      final storagePath = StoragePath.fromString('public/$key');

      final result = await Amplify.Storage.uploadFile(
        localFile: AWSFile.fromPath(file.path),

        // --- FIX 3 ---
        // The 'key:' parameter is renamed to 'path:'.
        path: storagePath,

        options: options,
        onProgress: (progress) {
          safePrint('Fraction completed: ${progress.fractionCompleted}');
        },
      ).result;

      // --- FIX 4 ---
      // The result property 'key' is now 'path'.
      safePrint('Successfully uploaded file: ${result.uploadedItem.path}');
      return result.uploadedItem.path;

    } catch (e) {
      return 'link';
    }
  }
  // void pickPanFile() async {
  //   try {
  //     setState(() {
  //       isLoading = true;
  //     });
  //     panCardresult = await FilePicker.platform.pickFiles(
  //       type: FileType.custom,
  //       allowedExtensions: ['pdf'],
  //       allowMultiple: false,
  //     );
  //     if (panCardresult != null) {
  //       panCardName = panCardresult!.files.first.name;
  //       panCardpickedFile=panCardresult!.files.first;
  //       panlink= await upload(File(panCardpickedFile!.path!),'panCard');
  //       // fileToDisplay = File(result!.files.first.toString()); // path for displaying image(use whenever required)
  //     }
  //     setState(() {
  //       isLoading = false;
  //     });
  //   } catch (e) {
  //     log(e.toString());
  //   }
  // }
  void pickPanFile() async {
    try {
      setState(() {
        isLoading = true;
      });

      XFile? pickedFile = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 50, // You can adjust the quality as needed
      );

      if (pickedFile != null) {
        panCardName = pickedFile.name;
        panCardpickedFile = PlatformFile(
          name: pickedFile.name,
          size: await pickedFile.length(),
          bytes: await pickedFile.readAsBytes(),
        );

        panlink = await upload(File(pickedFile.path), 'panCard');
        // fileToDisplay = File(pickedFile.path); // path for displaying image(use whenever required)
      }

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      log(e.toString());
    }
  }
  // void pickDrivingFile() async {
  //   try {
  //     setState(() {
  //       isLoading = true;
  //     });
  //     drivingCardresult = await FilePicker.platform.pickFiles(
  //       type: FileType.custom,
  //       allowedExtensions: ['pdf'],
  //       allowMultiple: false,
  //     );
  //     if (drivingCardresult != null) {
  //       drivingCardName = drivingCardresult!.files.first.name;
  //       drivingCardpickedFile=drivingCardresult!.files.first;
  //       drivinglink= await upload(File(drivingCardpickedFile!.path!),'drivingCard');
  //       // fileToDisplay = File(result!.files.first.toString()); // path for displaying image(use whenever required)
  //     }
  //     setState(() {
  //       isLoading = false;
  //     });
  //   } catch (e) {
  //     log(e.toString());
  //   }
  // }
  void pickDrivingFile() async {
    try {
      setState(() {
        isLoading = true;
      });

      XFile? pickedFile = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 50,
      );

      if (pickedFile != null) {
        drivingCardName = pickedFile.name;
        drivingCardpickedFile = PlatformFile(
          name: pickedFile.name,
          size: await pickedFile.length(),
          bytes: await pickedFile.readAsBytes(),
        );

        drivinglink = await upload(File(pickedFile.path), 'drivingCard');
        // fileToDisplay = File(pickedFile.path); // path for displaying image(use whenever required)
      }

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      log(e.toString());
    }
  }
  // void pickBankProofFile() async {
  //   try {
  //     setState(() {
  //       isLoading = true;
  //     });
  //     bankProofresult = await FilePicker.platform.pickFiles(
  //       type: FileType.custom,
  //       allowedExtensions: ['pdf'],
  //       allowMultiple: false,
  //     );
  //     if (bankProofresult != null) {
  //       bankProofName = bankProofresult!.files.first.name;
  //       bankProofpickedFile=bankProofresult!.files.first;
  //       bankProoflink= await upload(File(bankProofpickedFile!.path!),'bankProof');
  //       // fileToDisplay = File(result!.files.first.toString()); // path for displaying image(use whenever required)
  //     }
  //     setState(() {
  //       isLoading = false;
  //     });
  //   } catch (e) {
  //     log(e.toString());
  //   }
  // }
  void pickBankProofFile() async {
    try {
      setState(() {
        isLoading = true;
      });

      XFile? pickedFile = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 50,
      );

      if (pickedFile != null) {
        bankProofName = pickedFile.name;
        bankProofpickedFile = PlatformFile(
          name: pickedFile.name,
          size: await pickedFile.length(),
          bytes: await pickedFile.readAsBytes(),
        );

        bankProoflink = await upload(File(pickedFile.path), 'bankProof');
        // fileToDisplay = File(pickedFile.path); // path for displaying image(use whenever required)
      }

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      log(e.toString());
    }
  }
  var textStyle = TextStyle(
    overflow: TextOverflow.fade,
    color: Colors.black,
    fontSize: 15,
  );
@override
  void initState() {
    // TODO: implement initState
    super.initState();
    _controller = TabController(length: 5, vsync: this);
    _controller.addListener(() {
      setState(() {
        _selectedIndex = _controller.index;
      });
    });
    fetchData();

  }
  @override
  void dispose() {
    // TODO: implement dispose
    _controller.dispose();
    super.dispose();

  }
  void populateBrandDropdown() async {
    List<String> colleges = await _dataController.getAllBrandNames();
    setState(() {
     List<String> itemsBrand = colleges.toList();
      items=items+itemsBrand;
      brandDropDown = "Select Brand"; // Set the default value
    });
  }
  // void vendorDropdown() async {
  //   List<String> colleges = await _dataController.getAllVendorNames();
  //   setState(() {
  //     List<String> itemsVendor = colleges.toList();
  //     items6=items6+itemsVendor;
  //     vendorDropDown = "Select Vendor"; // Set the default value
  //   });
  // }
  void populateHubDropdown() async {
    List<String> colleges = await _dataController.getAllHubNames();
    setState(() {
      List<String> itemsHub = colleges.toList();
      items1 = items1+itemsHub;
      hubDropDown = "Select Hub"; // Set the default value
    });
  }
  Future<void> populateStoreDropdown(String brandName) async {
    List<String> colleges = await _dataController.getAllStoreNames(brandName);
    print(colleges);
    print(items2);
    setState(() {
      List<String> itemsStore = colleges.toList();
      print(itemsStore);
      items2=["Select Store"];
      items2 = items2+itemsStore;
      print(items2);
      storeDropDown = "Select Store"; // Set the default value
    });
  }
  void populateTeamLeaderDropdown() async {
    List<String> colleges = await _dataController.getAllTeamLeaderNames();
    setState(() {
      List<String> itemsTeamLeader = colleges.toList();
      items3 = items3+itemsTeamLeader;
      teamLeaderDropDown ="Select Team Leader"; // Set the default value
    });
  }
  Future<void> _fetchExistingOnBoardingInfo() async {
   OnBoardingModel? existingOnBoardingInfo = await _dataController.getFirstOnBoardingInfo();
print(existingOnBoardingInfo);
    if (existingOnBoardingInfo != null) {
      // Update the input fields with the existing data

        firstNameController.text = existingOnBoardingInfo.firstname ?? '';
        print('first name ${firstNameController.text}');
        lastNameController.text =
            existingOnBoardingInfo.lastname ??'';
        cityNameController.text=existingOnBoardingInfo.city??'';
        emailController.text = existingOnBoardingInfo.email ?? '';
        // mobileNoController.text =
        //     existingOnBoardingInfo.mobile.toString() ?? '';
       if(brandDropDown.isNull) {
         List<String> colleges = await _dataController.getAllBrandNames();
         setState(() {
           List<String> itemsBrand = colleges.toList();
           items=items+itemsBrand;
           brandDropDown =  existingOnBoardingInfo.brand ??"Select Brand"; // Set the default value
         });
       }
        if(hubDropDown.isNull) {
          List<String> colleges = await _dataController.getAllHubNames();
          setState(() {
            List<String> itemsHub = colleges.toList();
            items1 = items1+itemsHub;
            hubDropDown = existingOnBoardingInfo.hub ?? "Select Hub"; // Set the default value
          });
        }
        if(teamLeaderDropDown.isNull) {
          // List<String> colleges = await _dataController.getAllTeamLeaderNames();
          setState(() {
            // List<String> itemsTeamLeader = colleges.toList();
            // items3 = items3+itemsTeamLeader;
            items3.add(existingOnBoardingInfo.teamLeader);
            teamLeaderDropDown =existingOnBoardingInfo.teamLeader ?? "Select Team Leader"; // Set the default value
          });
        }
        if(storeDropDown.isNull) {
          // List<String> colleges = await _dataController.getAllStoreNames(
          //     brandDropDown!);
          setState(() {
            // List<String> itemsStore = colleges.toList();
            // items2 = items2+itemsStore;
            items2.add(existingOnBoardingInfo.store!);
            storeDropDown = existingOnBoardingInfo.store ??  "Select Store";
            // Set the default value
          });
          print(items2);
        }// Set the default value
    }else{
      populateBrandDropdown();
      populateHubDropdown();
      populateStoreDropdown("brandName");
      populateTeamLeaderDropdown();
    }
  }
  Future<void> _fetchExistingBasicDetailsInfo() async {
    // Replace 'BasicInfoModel' with the actual model name for basic details
    RidersBasicDetailsModel? existingBasicDetailsInfo = await _dataController.getFirstRiderBasicDetailsInfo();
print('data $existingBasicDetailsInfo');
    if (existingBasicDetailsInfo != null) {
      // Populate the UI fields with the existing data
      // if(vendorDropDown.isNull) {
      //   List<String> colleges = await _dataController.getAllVendorNames();
      //   setState(() {
      //     List<String> itemsVendor = colleges.toList();
      //     items6=items6+itemsVendor;
      //     vendorDropDown = existingBasicDetailsInfo.vendor ??"Select Vendor"; // Set the default value
      //   });
      // }
      if(_selecteddob.isNull) {
         _selecteddob = DateTime.parse(existingBasicDetailsInfo.dob);
      }
      if(genderDropDown.isNull) {
      genderDropDown = existingBasicDetailsInfo.gender;}
      fatherNameController.text = existingBasicDetailsInfo.fatherName;
      if(nationalityDropDown.isNull) {
      nationalityDropDown = existingBasicDetailsInfo.nationality;}
      emergencyContactController.text = existingBasicDetailsInfo.emergencyContact.toString();
      alternateNoController.text = existingBasicDetailsInfo.alternateNumber.toString();
      alternateContactNoController.text = existingBasicDetailsInfo.alternativeContactNumber;
    }else{
      genderDropDown='Select Gender';
      nationalityDropDown='Select Nationality';
      // vendorDropdown();
      _selecteddob = DateTime.now();
    }
  }
  Future<void> _fetchFirstRiderAddressInfo() async {
    // Replace 'AddressInfoModel' with the actual model name for address details
    RidersAddressModel? firstRiderAddressInfo = await _dataController.getRiderAddressInfo();

    if (firstRiderAddressInfo != null) {
      // Populate the UI fields with the first rider's address data
      currentAddressController.text = firstRiderAddressInfo.currentaddline1;
      currentAddress2Controller.text = firstRiderAddressInfo.currentaddline2;
      googleAddressController.text = firstRiderAddressInfo.googleaddress ?? '';
      streetAddressController.text = firstRiderAddressInfo.street;
      cityAddressController.text = firstRiderAddressInfo.city;
      stateAddressController.text = firstRiderAddressInfo.state;
      landmarkAddressController.text = firstRiderAddressInfo.landmark;
      pincodeAddressController.text = firstRiderAddressInfo.pincode.toString();
      first=firstRiderAddressInfo.sameAsCurrent;
      // You can similarly populate the permanent address fields if needed
      permanentAddressController.text = firstRiderAddressInfo.permanentaddline1;
      permanentAddress1Controller.text = firstRiderAddressInfo.permanentaddline2;
      googleAddress1Controller.text = firstRiderAddressInfo.googleaddress2 ?? '';
      streetAddress1Controller.text = firstRiderAddressInfo.street1;
      cityAddress1Controller.text = firstRiderAddressInfo.city1;
      stateAddress1Controller.text = firstRiderAddressInfo.state1;
      landmarkAddress1Controller.text = firstRiderAddressInfo.landmark1;
      pincodeAddress1Controller.text = firstRiderAddressInfo.pincode1.toString();
    }
  }
  Future<void> _fetchFirstAadharInfo() async {
    // Replace 'AadharCardDetailsModel' with the actual model name for Aadhar card details
    AadharCardDetailsModel? firstRiderAadharInfo = await _dataController.getAadharDetailsInfo();

    if (firstRiderAadharInfo != null) {
      // Populate the UI fields with the first rider's Aadhar card data
      aadharCardNameController.text = firstRiderAadharInfo.idcardname;
      aadharCardNoController.text = firstRiderAadharInfo.externalid.toString();
      if(_selectedaadhardob.isNull) {
        _selectedaadhardob = DateTime.parse(firstRiderAadharInfo.aadhardob);
      }
      aadharCardName = firstRiderAadharInfo.aadharcardimage;
     aadharlink =firstRiderAadharInfo.aadharcardimage;
      aadharcardStatus=firstRiderAadharInfo.aadharcardStatus;
    }else{
      _selectedaadhardob=DateTime.now();
    }
  }
  Future<void> _fetchFirstPANInfo() async {
    // Replace 'PanCardDetailsModel' with the actual model name for PAN card details
    PanCardDetailsModel? firstRiderPANInfo = await _dataController.getPanCardDetailsInfo();
    if (firstRiderPANInfo != null) {
      // Populate the UI fields with the first rider's PAN card data
      panCardNameController.text = firstRiderPANInfo.pancardname;
      panCardNoController.text = firstRiderPANInfo.pancardnumber;
      if(_selectedpandob.isNull){
      _selectedpandob = DateTime.parse(firstRiderPANInfo.pancarddob);}
      panCardName = firstRiderPANInfo.pancardimage;
      panlink=firstRiderPANInfo.pancardimage;
      pancardStatus=firstRiderPANInfo.pancardStatus;
    }else{
      _selectedpandob=DateTime.now();
    }
  }
  Future<void> _fetchFirstDrivingInfo() async {
    // Replace 'DrivingLicenseDetailsModel' with the actual model name for driving license details
    DrivingLicenseDetailsModel? firstRiderDrivingInfo = await _dataController.getDrivingDetailsInfo();
    if (firstRiderDrivingInfo != null) {
      // Populate the UI fields with the first rider's driving license data
      drivingCardNameController.text = firstRiderDrivingInfo.drivinglicensename;
      drivingCardNoController.text = firstRiderDrivingInfo.drivinglicensenum.toString();
      if(_selecteddrivingdob.isNull){
      _selecteddrivingdob = DateTime.parse(firstRiderDrivingInfo.drivinglicensedob);}
      if(_selecteddrivingexpiredob.isNull){
      _selecteddrivingexpiredob = DateTime.parse(firstRiderDrivingInfo.drivingexpire);}
      drivingCardName = firstRiderDrivingInfo.drivinglicenseimage;
      drivinglink=firstRiderDrivingInfo.drivinglicenseimage;
      drivinglicenceStatus=firstRiderDrivingInfo.drivinglicenceStatus;
    }else{
      _selecteddrivingdob=DateTime.now();
      _selecteddrivingexpiredob=DateTime.now();
    }
  }
  Future<void> _fetchFirstRiderBankInfo() async {
    // Replace 'RidersBankDetailsModel' with the actual model name for bank details
    RidersBankDetailsModel? firstRiderBankInfo = await _dataController.getRiderBankInfo();
    if (firstRiderBankInfo != null) {
      // Populate the UI fields with the first rider's bank details
      accountHolderNameController.text = firstRiderBankInfo.accountholdername;
      accountNoController.text = firstRiderBankInfo.accountnumber.toString();
      bankNameController.text = firstRiderBankInfo.bankname;
      ifscCodeController.text = firstRiderBankInfo.ifsccode;
      bankBranchNameController.text = firstRiderBankInfo.bankbranchname;
      bankProofName = firstRiderBankInfo.bankProof;
      bankProoflink=firstRiderBankInfo.bankProof;
      bankverifyStatus=firstRiderBankInfo.bankverifyStatus;
    }
  }

  Future<String> fetchData() async {
    setState(() {
      isLoading1 = true; // Set isLoading to false to hide the circular progress indicator
    });
   await _fetchExistingOnBoardingInfo();
   await _fetchExistingBasicDetailsInfo();
   await _fetchFirstRiderAddressInfo();
   await _fetchFirstAadharInfo();
   await _fetchFirstPANInfo();
   await _fetchFirstDrivingInfo();
   await _fetchFirstRiderBankInfo();
    setState(() {
      isLoading1 = false; // Set isLoading to false to hide the circular progress indicator
    });
    print(_dataController.hubMap);
    return "Data fetched successfully";
  }

  @override
  Widget build(BuildContext context) {
    final inputBorder = OutlineInputBorder(

        borderRadius: BorderRadius.circular(10),
        borderSide: Divider.createBorderSide(context));
    final focusBorder = OutlineInputBorder(

        borderRadius: BorderRadius.circular(10),
        borderSide:BorderSide(width: 3, color: Colors.red));
      return DefaultTabController(
        length: 5,
        child: Scaffold(
            body: NestedScrollView(
              headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
                return <Widget>[
                  SliverAppBar(
                    backgroundColor: Colors.white,
                    title: Text('Boarding Page'.tr,style: TextStyle(
                        color: Colors.black
                    ),),
                    actions: [
                      Container(
                        margin: EdgeInsets.only(right: 7,top: 5,bottom: 5),
                        child: IconButton(onPressed: () {
                          builddialog();
                        }, icon:Icon(Icons.language,color: Colors.black,),

                )
                      ),
                      Container(
                          margin: EdgeInsets.only(right: 10,top: 5,bottom: 5),
                          child: IconButton(onPressed: () {
                            authController.logout();
                          }, icon: Icon(Icons.logout,color: Colors.black,),

                          )
                      ),
                    ],
                    pinned: true,
                    floating: true,
                    bottom: TabBar(
                      controller: _controller,
                      isScrollable: true,
                      labelColor: Colors.black,
                      unselectedLabelColor: Colors.blueAccent,
                      labelStyle: TextStyle(
                          fontSize: 18
                      ),
                      indicator: BoxDecoration(
                        borderRadius: BorderRadius.circular(25), // Creates border
                        color: Colors.blueAccent,
                      ),
                    dividerColor: Colors.black,

                    indicatorPadding: EdgeInsets.only(left: 1,right: 1,bottom: 3),
                      tabs: [
                        _buildTab('ON-BOARDING'.tr, _areOnBoardingFieldsEmpty()==true?Colors.red:Colors.white),
                        _buildTab('BASIC DETAILS'.tr,_areBasicDetailsFieldsEmpty()==true?Colors.red:Colors.white),
                        _buildTab('ADDRESS'.tr, _areAddressFieldsEmpty()==true?Colors.red:Colors.white),
                        _buildTab('DOC VERIFICATION'.tr,_areAadharFieldsEmpty()||_arePanFieldsEmpty()||_areDrivingFieldsEmpty()==true?Colors.red:Colors.white),
                        _buildTab('BANK VERIFICATION'.tr,_areBankProofFieldsEmpty()==true?Colors.red:Colors.white),
                      ],
                    ),
                  ),
                ];
              },
              body: TabBarView(
                controller: _controller,
                children: <Widget>[
               isLoading1?Center(child: CircularProgressIndicator()):Container(
                    margin: EdgeInsets.only(left: 15,right: 15,top: 15),
                    child: ListView(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("First Name".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                controller: firstNameController,

                                decoration:  getInputDecoration(isEmpty: firstNameController.text.isEmpty,),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Last Name".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                controller: lastNameController,
                                decoration: getInputDecoration( isEmpty:lastNameController.text.isEmpty)
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("City".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                  controller: cityNameController,
                                  decoration: getInputDecoration( isEmpty:cityNameController.text.isEmpty)
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Email".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                controller: emailController,
                                decoration: getInputDecoration(isEmpty:emailController.text.isEmpty,isemailvalid: isEmailValid(emailController.text))
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        // Row(
                        //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        //   children: [
                        //     Container(
                        //       width: MediaQuery.of(context).size.width*0.4,
                        //       child: Text("Mobile".tr,style: TextStyle(
                        //           color: Colors.grey.shade700,
                        //           fontSize: 17
                        //       ),),
                        //     ),
                        //     Container(
                        //       width: MediaQuery.of(context).size.width*0.5,
                        //       child: TextField(
                        //         maxLength: 10,
                        //         keyboardType: TextInputType.number,
                        //         controller: mobileNoController,
                        //         decoration: getInputDecoration(isEmpty:mobileNoController.text.isEmpty,ismobilevalid:isMobileNumberValid(mobileNoController.text))
                        //       ),
                        //     ),
                        //   ],
                        // ),
                        // SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Brand".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            Container(
                                decoration: getBoxDecoration(brandDropDown=="Select Brand"),
                                width: MediaQuery.of(context).size.width*0.5,

                                child:DropdownButton(
                                  padding: EdgeInsets.only(left: 10),
                                  borderRadius: BorderRadius.circular(10),
                                  isExpanded: true,
                                  underline: Container(),
                                  // Initial Value
                                  dropdownColor: Colors.white,
                                  style: textStyle,
                                  value: brandDropDown,

                                  // Down Arrow Icon
                                  icon: const Icon(Icons.keyboard_arrow_down),

                                  // Array list of items
                                  items: items.map((String items) {
                                    return DropdownMenuItem(
                                      value: items,
                                      child: Text(items),
                                    );
                                  }).toList(),
                                  // After selecting the desired option,it will
                                  // change button value to selected value
                                  onChanged: (String? newValue) {
                                    setState(() {
                                      if (newValue == "Select Brand") {
                                        brandDropDown = "Select Brand"; // Set it back to null if "Select Brand" is chosen
                                      }else {
                                        brandDropDown = newValue!;
                                        print(brandDropDown);
                                        items2=[];
                                        populateStoreDropdown(brandDropDown!);
                                      }
                                    });
                                  },
                                )
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Hub".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            Container(
                                decoration: getBoxDecoration(hubDropDown=="Select Hub"),
                                width: MediaQuery.of(context).size.width*0.5,
                                child:DropdownButton(
                                  underline: Container(),
                                  borderRadius: BorderRadius.circular(10),
                                  isExpanded: true,
                                  // Initial Value
                                  dropdownColor: Colors.white,
                                  style: textStyle,
                                  value: hubDropDown,

                                  // Down Arrow Icon
                                  icon: const Icon(Icons.keyboard_arrow_down),

                                  // Array list of items
                                  items: items1.map((String items) {
                                    return DropdownMenuItem(
                                      value: items,
                                      child: Text(items),
                                    );
                                  }).toList(),
                                  // After selecting the desired option,it will
                                  // change button value to selected value
                                  onChanged: (String? newValue) {

                                    setState(() {

                                        hubDropDown = newValue!;
                                        hubUid = _dataController.hubMap.value[hubDropDown]!;
                                        print(hubUid);

                                    });
                                  },
                                )
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Stores".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            Container(
                                decoration: getBoxDecoration(storeDropDown=="Select Store"||storeDropDown.isNull),
                                width: MediaQuery.of(context).size.width*0.5,
                                child:DropdownButton(
                                  underline: Container(),
                                  hint: Text("Select Store"),
                                  borderRadius: BorderRadius.circular(10),
                                  isExpanded: true,
                                  // Initial Value
                                  dropdownColor: Colors.white,
                                  style: textStyle,
                                  value: storeDropDown,

                                  // Down Arrow Icon
                                  icon: const Icon(Icons.keyboard_arrow_down),

                                  // Array list of items
                                  items: items2.map((String items) {
                                    return DropdownMenuItem(
                                      value: items,
                                      child: Text(items),
                                    );
                                  }).toList(),
                                  // After selecting the desired option,it will
                                  // change button value to selected value
                                  onChanged: (String? newValue) {
                                    setState(() {
                                      storeDropDown = newValue!;
                                    });
                                  },
                                )
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Team Leader".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            Container(
                                decoration: getBoxDecoration(teamLeaderDropDown=="Select Team Leader"),
                                width: MediaQuery.of(context).size.width*0.5,
                                child:DropdownButton(
                                  underline: Container(),
                                  borderRadius: BorderRadius.circular(10),
                                  isExpanded: true,
                                  // Initial Value
                                  dropdownColor: Colors.white,
                                  style: textStyle,
                                  value: teamLeaderDropDown,

                                  // Down Arrow Icon
                                  icon: const Icon(Icons.keyboard_arrow_down),

                                  // Array list of items
                                  items: items3.map((String items) {
                                    return DropdownMenuItem(
                                      value: items,
                                      child: Text(items),
                                    );
                                  }).toList(),
                                  // After selecting the desired option,it will
                                  // change button value to selected value
                                  onChanged: (String? newValue) {
                                    setState(() {
                                      teamLeaderDropDown = newValue!;
                                    });
                                  },
                                )
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        MyButton(label: "Save".tr, onTap: () async {
                          await _addBoardingInfoToDb();
                        })
                      ],
                    ),
                  ),
                  isLoading1?Center(child: CircularProgressIndicator()):Container(
                    margin: EdgeInsets.only(left: 15,right: 15,top: 15),
                    child: ListView(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Gender".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            Container(
                                decoration: getBoxDecoration(genderDropDown=="Select Gender"),
                                width: MediaQuery.of(context).size.width*0.5,
                                child:DropdownButton(
                                  underline: Container(),
                                  borderRadius: BorderRadius.circular(10),
                                  isExpanded: true,
                                  // Initial Value
                                  dropdownColor: Colors.white,
                                  style: textStyle,
                                  value: genderDropDown,

                                  // Down Arrow Icon
                                  icon: const Icon(Icons.keyboard_arrow_down),

                                  // Array list of items
                                  items: items4.map((String items) {
                                    return DropdownMenuItem(
                                      value: items,
                                      child: Text(items),
                                    );
                                  }).toList(),
                                  // After selecting the desired option,it will
                                  // change button value to selected value
                                  onChanged: (String? newValue) {
                                    setState(() {
                                      genderDropDown = newValue!;
                                    });
                                  },
                                )
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("DOB".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            GestureDetector(
                              onTap: ()async{
                                _selecteddob = await _getDateFromUser();
                                print(_selecteddob);
                                setState(() {
                                });

                              },
                              child: Container(
                                decoration: getBoxDecoration(DateFormat.yMd().format(_selecteddob!)==DateFormat.yMd().format(DateTime.now())),
                                width: MediaQuery.of(context).size.width*0.5,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(DateFormat.yMd().format(_selecteddob??DateTime.now()),),
                                    IconButton(
                                      icon: Icon(
                                        Icons.calendar_today_outlined,
                                        color: Colors.grey,
                                      ),
                                      onPressed: () async {
                                        _selecteddob = await _getDateFromUser();
                                        print(_selecteddob);
                                        setState(() {
                                        });
                                      },
                                    ),
                                  ],
                                )
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Nationality".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            Container(
                                decoration: getBoxDecoration(nationalityDropDown=="Select Nationality"),
                                width: MediaQuery.of(context).size.width*0.5,
                                child:DropdownButton(
                                  underline: Container(),
                                  borderRadius: BorderRadius.circular(10),
                                  isExpanded: true,
                                  // Initial Value
                                  dropdownColor: Colors.white,
                                  style: textStyle,
                                  value: nationalityDropDown,

                                  // Down Arrow Icon
                                  icon: const Icon(Icons.keyboard_arrow_down),

                                  // Array list of items
                                  items: items5.map((String items) {
                                    return DropdownMenuItem(
                                      value: items,
                                      child: Text(items),
                                    );
                                  }).toList(),
                                  // After selecting the desired option,it will
                                  // change button value to selected value
                                  onChanged: (String? newValue) {
                                    setState(() {
                                      nationalityDropDown = newValue!;
                                    });
                                  },
                                )
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Father Name".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                controller: fatherNameController,
                                decoration: getInputDecoration(isEmpty:fatherNameController.text.isEmpty,)
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Alternate No".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                maxLength: 10,
                                keyboardType: TextInputType.number,
                                controller: alternateNoController,
                                decoration: getInputDecoration(isEmpty:alternateNoController.text.isEmpty,ismobilevalid:isMobileNumberValid(alternateNoController.text))
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Alternate Contact No-Relationship".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                controller: alternateContactNoController,
                                decoration: getInputDecoration(isEmpty: alternateContactNoController.text.isEmpty,),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Emergency Contact".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                maxLength: 10,
                                keyboardType: TextInputType.number,
                                controller: emergencyContactController,
                                decoration: getInputDecoration(isEmpty: emergencyContactController.text.isEmpty,ismobilevalid:isMobileNumberValid(emergencyContactController.text)),
                              ),
                            ),

                          ],
                        ),
                        SizedBox(height: 25,),
                        MyButton(label: "Save".tr, onTap: () async {
                          await _addBasicInfoToDb();
                        })


                      ],
                    ),
                  ),
                  isLoading1?Center(child: CircularProgressIndicator()):Container(
                    margin: EdgeInsets.only(left: 15,right: 15),
                    child: ListView(
                      children: [
                        Text('Current Address'.tr,style: TextStyle(fontSize: 28,color: Colors.grey),),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Current Address Line 1".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                controller: currentAddressController,
                                decoration: getInputDecoration(isEmpty:currentAddressController.text.isEmpty,),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Current Address Line 2".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                controller: currentAddress2Controller,
                                decoration: getInputDecoration(isEmpty:currentAddress2Controller.text.isEmpty,),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Google Address".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                onChanged: (input) {
                                  // Call the fetchAddressSuggestions function to fetch address suggestions based on input.
                                  addressController.fetchAddressSuggestions(input);
                                  setState(() {

                                  });
                                },
                                controller: googleAddressController,
                                decoration: getInputDecoration(isEmpty: googleAddressController.text.isEmpty, ),
                              ),
                            ),
                          ],
                        ),
                        if(addressController.googleAddressSuggestions.isNotEmpty)
                        Obx(
                              () {
                            return ListView.builder(
                              shrinkWrap: true,
                              itemCount: addressController.googleAddressSuggestions.length,
                              itemBuilder: (context, index) {
                                final suggestion = addressController.googleAddressSuggestions[index];
                                return ListTile(
                                  selectedColor: Colors.grey,
                                  title: Text(suggestion.description),
                                  onTap: () async {
                                    // When a suggestion is tapped, update the text field and other address fields.
                                    googleAddressController.text = suggestion.description;

                                    // addressController.updateAddressFields(suggestion);
setState(() {
  addressController.googleAddressSuggestions=<AddressSuggestions>[].obs;
});



                                  },
                                );
                              },
                            );
                          },
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Street".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                controller: streetAddressController,
                                decoration: getInputDecoration(isEmpty:streetAddressController.text.isEmpty,),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("City".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                controller: cityAddressController,
                                decoration: getInputDecoration(isEmpty:cityAddressController.text.isEmpty, ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("State".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                controller: stateAddressController,
                                decoration:getInputDecoration(isEmpty:stateAddressController.text.isEmpty, ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Landmark".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                controller: landmarkAddressController,
                                decoration: getInputDecoration( isEmpty: landmarkAddressController.text.isEmpty,),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Pincode".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                maxLength: 6,
                                keyboardType: TextInputType.number,
                                controller: pincodeAddressController,
                                decoration: getInputDecoration(isEmpty:pincodeAddressController.text.isEmpty,ispinCodevalid:isSixDigitPincode(pincodeAddressController.text)),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Text('Permanent Address'.tr,style: TextStyle(fontSize: 28,color: Colors.grey),),
                        SizedBox(height: 10,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [

                            Container(
                              child: Checkbox(
                                checkColor: Colors.white,
                                activeColor: Colors.pink,
                                value: first,
                                onChanged: (bool? value) {
                                  setState(() {
                                    first = value!;
                                    print(first);
                                    if(first==true){
                                      _addAddress();
                                    }else{
                                      _removeAddress();
                                    }
                                  });
                                },
                              ),

                            ),
                            Container(
                              child: Text("Same as current address".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            )
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                              SizedBox(
                                width: MediaQuery.of(context).size.width*0.4,
                                child: Text("Permanent Address Line 1".tr,style: TextStyle(
                                    color: Colors.grey.shade700,
                                    fontSize: 17
                                ),),
                              ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                controller: permanentAddressController,
                                decoration: getInputDecoration( isEmpty: permanentAddressController.text.isEmpty,),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                              SizedBox(
                                width: MediaQuery.of(context).size.width*0.4,
                                child: Text("Permanent Address Line 2".tr,style: TextStyle(
                                    color: Colors.grey.shade700,
                                    fontSize: 17
                                ),),
                              ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                controller: permanentAddress1Controller,
                                decoration:getInputDecoration(isEmpty:permanentAddress1Controller.text.isEmpty, ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Google Address".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                onChanged: (input) {
                                  // Call the fetchAddressSuggestions function to fetch address suggestions based on input.
                                  addressController1.fetchAddressSuggestions(input);
                                  setState(() {

                                  });
                                },
                                controller: googleAddress1Controller,
                                decoration: getInputDecoration(isEmpty:googleAddress1Controller.text.isEmpty,),
                              ),
                            ),
                          ],
                        ),
                        if(addressController1.googleAddressSuggestions.isNotEmpty)
                          Obx(
                                () {
                              return ListView.builder(
                                shrinkWrap: true,
                                itemCount: addressController1.googleAddressSuggestions.length,
                                itemBuilder: (context, index) {
                                  final suggestion = addressController1.googleAddressSuggestions[index];
                                  return ListTile(
                                    selectedColor: Colors.grey,
                                    title: Text(suggestion.description),
                                    onTap: () async {
                                      // When a suggestion is tapped, update the text field and other address fields.
                                      googleAddress1Controller.text = suggestion.description;

                                      // addressController.updateAddressFields(suggestion);
                                      setState(() {
                                        addressController1.googleAddressSuggestions=<AddressSuggestions1>[].obs;
                                      });



                                    },
                                  );
                                },
                              );
                            },
                          ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Street".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                controller: streetAddress1Controller,
                                decoration: getInputDecoration(isEmpty:streetAddress1Controller.text.isEmpty,),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("City".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                controller: cityAddress1Controller,
                                decoration:getInputDecoration(isEmpty: cityAddress1Controller.text.isEmpty, ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("State".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                controller: stateAddress1Controller,
                                decoration: getInputDecoration(isEmpty: stateAddress1Controller.text.isEmpty,),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Landmark".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                controller: landmarkAddress1Controller,
                                decoration: getInputDecoration(isEmpty: landmarkAddress1Controller.text.isEmpty, ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Pincode".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                maxLength: 6,
                                keyboardType: TextInputType.number,
                                controller: pincodeAddress1Controller,
                                decoration: getInputDecoration(isEmpty:pincodeAddress1Controller.text.isEmpty,ispinCodevalid:isSixDigitPincode(pincodeAddress1Controller.text)),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        MyButton(label: "Save".tr, onTap: () async {
                          await _addAddressInfoToDb();
                        })
                      ],
                    ),
                  ),
                  isLoading1?Center(child: CircularProgressIndicator()):Container(
                    margin: EdgeInsets.only(left: 15,right: 15),
                    child: ListView(
                      children: [
                        Text('Aadhar Card'.tr,style: TextStyle(fontSize: 28,color: Colors.grey),),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Aadhar card holder name".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                controller: aadharCardNameController,
                                decoration: getInputDecoration(isEmpty:aadharCardNameController.text.isEmpty),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Aadhar no".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),
                              ),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                maxLength: 12,
                                keyboardType: TextInputType.number,
                                controller: aadharCardNoController,
                                decoration: getInputDecoration(isEmpty: aadharCardNoController.text.isEmpty,isaadharvalid:isAadharNumber(aadharCardNoController.text) ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 5,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("ID Card DOB".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            GestureDetector(
                              onTap: ()async{
                                _selectedaadhardob = await _getDateFromUser();
                                print(_selectedaadhardob);
                                setState(() {
                                });

                              },
                              child: Container(
                                  decoration: getBoxDecoration(DateFormat.yMd().format(_selectedaadhardob!)==DateFormat.yMd().format(DateTime.now())),
                                  width: MediaQuery.of(context).size.width*0.5,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(DateFormat.yMd().format(_selectedaadhardob??DateTime.now()),),
                                      IconButton(
                                        icon: Icon(
                                          Icons.calendar_today_outlined,
                                          color: Colors.grey,
                                        ),
                                        onPressed: () async {
                                          _selectedaadhardob = await _getDateFromUser();
                                          print(_selectedaadhardob);
                                          setState(() {
                                          });
                                        },
                                      ),
                                    ],
                                  )
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 5,),
                        // --- DIGILOCKER UI ---
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Aadhar Verification".tr, style: TextStyle(
                                color: Colors.grey.shade700,
                                fontSize: 17
                            )),
                            SizedBox(height: 10),
                            GestureDetector(
                              onTap: () async {
                                // Disable click if already approved
                                if (aadharcardStatus != 'approved') {
                                  await startDigilockerFlow();
                                }
                              },
                              child: Container(
                                height: 50,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  // Green if verified, Blue if not
                                  color: aadharcardStatus == 'approved' ? Colors.green : Colors.blueAccent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Center(
                                  child: isLoading1
                                      ? CircularProgressIndicator(color: Colors.white)
                                      : Text(
                                    aadharcardStatus == 'approved'
                                        ? "Verified via DigiLocker ✅"
                                        : "Verify with DigiLocker",
                                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                            ),
                            if (aadharCardName != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text("Document: $aadharCardName", style: TextStyle(color: Colors.green)),
                              ),
                            SizedBox(height: 25),
                          ],
                        ),
                        // --- END DIGILOCKER UI ---
                        SizedBox(height: 25,),
                        aadharcardStatus=='approved'?Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Obx(
                                  () =>
                                  SizedBox(
                                      width: MediaQuery.of(context).size.width*0.4,
                                      child: MyButton1(label: isaadhar? "Loading...".tr:countController.seconds>0?"Wait ${countController.seconds} sec":"Saved & Verified".tr, onTap: () async {
                                        if(countController.seconds>0){
                                        }else{
                                          await _addAadharInfoToDb();

                                        }
                                      })
                                  ),
                            ),
                            // Container(
                            //     width: MediaQuery.of(context).size.width*0.3,
                            //     child: MyButton(label: "Save".tr, onTap: () async {
                            //
                            //     })
                            // ),

                          ],
                        ):Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Obx(
                                  () =>
                            SizedBox(
                                width: MediaQuery.of(context).size.width*0.4,
                                child: MyButton(label: isaadhar? "Loading...".tr:countController.seconds>0?"Wait ${countController.seconds} sec":"Save & Verify".tr, onTap: () async {
                                  if(countController.seconds>0){
                                  }else{
                                    await _addAadharInfoToDb();

                   }
                                })
                            ),
                            ),
                            // Container(
                            //     width: MediaQuery.of(context).size.width*0.3,
                            //     child: MyButton(label: "Save".tr, onTap: () async {
                            //
                            //     })
                            // ),

                          ],
                        ),
                        SizedBox(height: 25,),
                        Text('PAN Card'.tr,style: TextStyle(fontSize: 28,color: Colors.grey),),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("PAN card holder name".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                controller: panCardNameController,
                                decoration:getInputDecoration(isEmpty: panCardNameController.text.isEmpty, ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("PAN card no".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                textCapitalization: TextCapitalization.characters,
                                controller: panCardNoController,
                                decoration:getInputDecoration(isEmpty:panCardNoController.text.isEmpty,),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 5,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("PAN Card DOB".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            GestureDetector(
                              onTap: ()async{
                                _selectedpandob = await _getDateFromUser();
                                print(_selectedpandob);
                                setState(() {
                                });

                              },
                              child: Container(
                                  decoration: getBoxDecoration(DateFormat.yMd().format(_selectedpandob!)==DateFormat.yMd().format(DateTime.now())),
                                  width: MediaQuery.of(context).size.width*0.5,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(DateFormat.yMd().format(_selectedpandob??DateTime.now()),),
                                      IconButton(
                                        icon: Icon(
                                          Icons.calendar_today_outlined,
                                          color: Colors.grey,
                                        ),
                                        onPressed: () async {
                                          _selectedpandob = await _getDateFromUser();
                                          print(_selectedpandob);
                                          setState(() {
                                          });
                                        },
                                      ),
                                    ],
                                  )
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 5,),
                        MyInputField(
                          title: "Upload PAN Card".tr,
                          hint: panCardName != null?panCardName.toString():"No file chosen".tr,
                          widget: MyButton(label: "UPLOAD".tr, onTap: () async {
                            pickPanFile();
                          }),
                        ),
                        SizedBox(height: 25,),
                        pancardStatus=='approved'?Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [

                                  SizedBox(
                                      width: MediaQuery.of(context).size.width*0.4,
                                      child: MyButton1(label: ispan? "Loading...".tr:"Saved & Verified".tr, onTap: () async {
                                        if(ispan){
                                        }else{
                                          await _addPanInfoToDb();

                                        }
                                      })
                                  ),

                            // Container(
                            //     width: MediaQuery.of(context).size.width*0.3,
                            //     child: MyButton(label: "Save".tr, onTap: () async {
                            //
                            //     })
                            // ),

                          ],
                        ):Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [

                                  SizedBox(
                                      width: MediaQuery.of(context).size.width*0.4,
                                      child: MyButton(label: ispan? "Loading...".tr:"Save & Verify".tr, onTap: () async {
                                        if(ispan){
                                        }else{
                                          await _addPanInfoToDb();

                                        }
                                      })
                                  ),

                            // Container(
                            //     width: MediaQuery.of(context).size.width*0.3,
                            //     child: MyButton(label: "Save".tr, onTap: () async {
                            //
                            //     })
                            // ),

                          ],
                        ),
                        // Row(
                        //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        //   children: [
                        //     Container(
                        //         width: MediaQuery.of(context).size.width*0.3,
                        //         child: MyButton(label: ispan? "Loading...".tr:"Verify".tr, onTap: () async {
                        //           if(ispan){
                        //
                        //           }else{
                        //             callLambdaAPI2();
                        //           }
                        //           setState(() {
                        //
                        //           });
                        //         })
                        //     ),
                        //     Container(
                        //         width: MediaQuery.of(context).size.width*0.3,
                        //         child: MyButton(label: "Save".tr, onTap: () async {
                        //           await _addPanInfoToDb();
                        //         })
                        //     ),
                        //   ],
                        // ),
                        SizedBox(height: 25,),
                        Text('Driving Licence'.tr,style: TextStyle(fontSize: 28,color: Colors.grey),),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Driving Licence holder name".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                controller: drivingCardNameController,
                                decoration: getInputDecoration(isEmpty: drivingCardNameController.text.isEmpty,),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Driving Licence Number".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                controller: drivingCardNoController,
                                decoration:getInputDecoration(isEmpty: drivingCardNoController.text.isEmpty,),
                                textCapitalization: TextCapitalization.characters,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Driving Licence DOB".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            GestureDetector(
                              onTap: ()async{
                                _selecteddrivingdob = await _getDateFromUser();
                                print(_selecteddrivingdob);
                                setState(() {
                                });

                              },
                              child: Container(
                                  decoration: getBoxDecoration(DateFormat.yMd().format(_selecteddrivingdob!)==DateFormat.yMd().format(DateTime.now())),
                                  width: MediaQuery.of(context).size.width*0.5,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(DateFormat.yMd().format(_selecteddrivingdob??DateTime.now()),),
                                      IconButton(
                                        icon: Icon(
                                          Icons.calendar_today_outlined,
                                          color: Colors.grey,
                                        ),
                                        onPressed: () async {
                                          _selecteddrivingdob = await _getDateFromUser();
                                          print(_selecteddrivingdob);
                                          setState(() {
                                          });
                                        },
                                      ),
                                    ],
                                  )
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Driving Licence Expiration".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            GestureDetector(
                              onTap: ()async{
                                _selecteddrivingexpiredob = await _getDateFromUser();
                                print(_selecteddrivingexpiredob);
                                setState(() {
                                });

                              },
                              child: Container(
                                  decoration: getBoxDecoration(DateFormat.yMd().format(_selecteddrivingexpiredob!)==DateFormat.yMd().format(DateTime.now())),
                                  width: MediaQuery.of(context).size.width*0.5,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(DateFormat.yMd().format(_selecteddrivingexpiredob??DateTime.now()),),
                                      IconButton(
                                        icon: Icon(
                                          Icons.calendar_today_outlined,
                                          color: Colors.grey,
                                        ),
                                        onPressed: () async {
                                          _selecteddrivingexpiredob = await _getDateFromUser();
                                          print(_selecteddrivingexpiredob);
                                          setState(() {
                                          });
                                        },
                                      ),
                                    ],
                                  )
                              ),
                            ),

                          ],
                        ),
                        SizedBox(height: 5,),
                        MyInputField(
                          title: "Upload Driving Licence".tr,
                          hint: drivingCardName != null?drivingCardName.toString():"No file chosen".tr,
                          widget: MyButton(label: "UPLOAD".tr, onTap: () async {
                            pickDrivingFile();
                          }),
                        ),
                        SizedBox(height: 25,),
                        drivinglicenceStatus=='approved'?Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [

                                  SizedBox(
                                      width: MediaQuery.of(context).size.width*0.4,
                                      child: MyButton1(label: isDL? "Loading...".tr:"Saved & Verified".tr, onTap: () async {
                                        if(isDL){
                                        }else{
                                          await _addDrivingInfoToDb();

                                        }
                                      })
                                  ),

                            // Container(
                            //     width: MediaQuery.of(context).size.width*0.3,
                            //     child: MyButton(label: "Save".tr, onTap: () async {
                            //
                            //     })
                            // ),

                          ],
                        ):Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [

                                  SizedBox(
                                      width: MediaQuery.of(context).size.width*0.4,
                                      child: MyButton(label: isDL? "Loading...".tr:"Save & Verify".tr, onTap: () async {
                                        if(isDL){
                                        }else{
                                          await _addDrivingInfoToDb();

                                        }
                                      })
                                  ),

                            // Container(
                            //     width: MediaQuery.of(context).size.width*0.3,
                            //     child: MyButton(label: "Save".tr, onTap: () async {
                            //
                            //     })
                            // ),

                          ],
                        ),
                        // Row(
                        //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        //   children: [
                        //     Container(
                        //         width: MediaQuery.of(context).size.width*0.3,
                        //         child: MyButton(label: isDL? "Loading...".tr:"Verify".tr, onTap: () async {
                        //           if(isDL){
                        //
                        //           }else{
                        //             callLambdaAPI4();
                        //           }
                        //           setState(() {
                        //
                        //           });
                        //         })
                        //     ),
                        //     Container(
                        //         width: MediaQuery.of(context).size.width*0.3,
                        //         child: MyButton(label: "Save".tr, onTap: () async {
                        //           await _addDrivingInfoToDb();
                        //         })
                        //     ),
                        //
                        //   ],
                        // ),

                      ],
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(left: 15,right: 15),
                    child: ListView(
                      children: [
                        Text('Bank Verification'.tr,style: TextStyle(fontSize: 28,color: Colors.grey),),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Account holder name".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                controller: accountHolderNameController,
                                decoration: getInputDecoration(isEmpty: accountHolderNameController.text.isEmpty, ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Account Number".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                keyboardType: TextInputType.number,
                                controller: accountNoController,
                                decoration: getInputDecoration(isEmpty: accountNoController.text.isEmpty,isaccountvalid: isNumericAccountNumber(accountNoController.text)),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Bank Name".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                controller: bankNameController,
                                decoration: getInputDecoration(isEmpty: bankNameController.text.isEmpty, ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("IFSC Code".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                controller: ifscCodeController,
                                decoration: getInputDecoration(isEmpty:ifscCodeController.text.isEmpty, ),
                                textCapitalization: TextCapitalization.characters,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.4,
                              child: Text("Bank Branch Name".tr,style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 17
                              ),),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width*0.5,
                              child: TextField(
                                controller: bankBranchNameController,
                                decoration: getInputDecoration( isEmpty: bankBranchNameController.text.isEmpty,),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 5,),
                        MyInputField(
                          title: "Bank proof/passbook Upload".tr,
                          hint: bankProofName != null?bankProofName.toString():"No file chosen".tr,
                          widget: MyButton(label: "UPLOAD".tr, onTap: () async {
                            pickBankProofFile();
                          }),
                        ),
                        SizedBox(height: 25,),
                        bankverifyStatus=='approved'?Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [

                                  SizedBox(
                                      width: MediaQuery.of(context).size.width*0.4,
                                      child: MyButton1(label: isbank? "Loading...".tr:"Saved & Verified".tr, onTap: () async {
                                        if(isbank){
                                        }else{
                                          await _addBankInfoToDb();
                                        }
                                      })
                                  ),

                            // Container(
                            //     width: MediaQuery.of(context).size.width*0.3,
                            //     child: MyButton(label: "Save".tr, onTap: () async {
                            //
                            //     })
                            // ),

                          ],
                        ):Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [

                                  SizedBox(
                                      width: MediaQuery.of(context).size.width*0.4,
                                      child: MyButton(label: isbank? "Loading...".tr:"Save & Verify".tr, onTap: () async {
                                        if(isbank){
                                        }else{
                                          await _addBankInfoToDb();

                                        }
                                      })
                                  ),

                            // Container(
                            //     width: MediaQuery.of(context).size.width*0.3,
                            //     child: MyButton(label: "Save".tr, onTap: () async {
                            //
                            //     })
                            // ),

                          ],
                        ),
                        // Row(
                        //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        //   children: [
                        //     Container(
                        //             width: MediaQuery.of(context).size.width*0.3,
                        //             child: MyButton(label:isbank?"Laading...".tr:"Verify".tr, onTap: () async {
                        //
                        //
                        //               if(isbank){
                        //               }else{
                        //                 callLambdaAPI3();
                        //               }
                        //               setState(() {
                        //
                        //               });
                        //             })
                        //         ),
                        //     Container(
                        //         width: MediaQuery.of(context).size.width*0.3,
                        //         child: MyButton(label: "Save".tr, onTap: () async {
                        //           await _addBankInfoToDb();
                        //         })
                        //     ),
                        //
                        //   ],
                        // )
                      ],
                    ),
                  )

                ],
              ),
            )),
      );

    }

  Future<void> _addBoardingInfoToDb() async {
    if (_areOnBoardingFieldsEmpty()) {
      Get.snackbar("Error","Please fill Correct details",titleText: Text("Error",style: TextStyle(
        color: Colors.red
      ),), messageText: Text("Please fill Correct details",style: TextStyle(
          color: Colors.red
      ),),backgroundColor: Colors.white);
    } else {
      setState(() {
        isLoading1=true;
      });
    await _dataController.uploadBoardingInfo(firstNameController.text.replaceAll(' ', ''),
          lastNameController.text,
          emailController.text,
          brandDropDown!,
          hubDropDown!,
          storeDropDown!,
          teamLeaderDropDown!,
    cityNameController.text);

    _controller.animateTo(_selectedIndex += 1);

    setState(() {
isLoading1=false;
    });
      FirebaseMessaging firebaseMessaging=FirebaseMessaging.instance;
      await firebaseMessaging.requestPermission(
          alert: true,
          announcement: true,
          badge: true,
          carPlay: true,
          criticalAlert: true,
          provisional: true,
          sound: true
      );
      await firebaseMessaging.subscribeToTopic(hubUid);
    }
  }
  Future<void> _addBasicInfoToDb() async {
    if (_areBasicDetailsFieldsEmpty()) {
      Get.snackbar("Error","Please fill Correct details",titleText: Text("Error",style: TextStyle(
          color: Colors.red
      ),), messageText: Text("Please fill Correct details",style: TextStyle(
          color: Colors.red
      ),),backgroundColor: Colors.white);
    } else {
      setState(() {
        isLoading1=true;
      });
      await _dataController.uploadRidersBasicDetails(
        // vendorDropDown.toString(),
          DateFormat('yyyy-MM-dd').format(_selecteddob!),
        genderDropDown.toString(),
        fatherNameController.text,
        nationalityDropDown.toString(),
int.parse(emergencyContactController.text),
          int.parse(alternateNoController.text),
        alternateContactNoController.text
      );

      setState(() {
        isLoading1=false;
      });
      _controller.animateTo(_selectedIndex += 1);
    }
  }
  Future<void> _addAddressInfoToDb() async {
    if (_areAddressFieldsEmpty()) {
      Get.snackbar("Error","Please fill Correct details",titleText: Text("Error",style: TextStyle(
          color: Colors.red
      ),), messageText: Text("Please fill Correct details",style: TextStyle(
          color: Colors.red
      ),),backgroundColor: Colors.white);
    } else {
      setState(() {
        isLoading1=true;
      });
      await _dataController.uploadRidersAddressDetails(
          currentAddressController.text,
          currentAddress2Controller.text,
          googleAddressController.text,
          streetAddressController.text,
          cityAddressController.text,
          stateAddressController.text,
          landmarkAddressController.text,
          int.parse(pincodeAddressController.text),
          first, permanentAddressController.text,
          permanentAddress1Controller.text,
          googleAddress1Controller.text,
          streetAddress1Controller.text,
          cityAddress1Controller.text, stateAddress1Controller.text,
          landmarkAddress1Controller.text,
          int.parse(pincodeAddress1Controller.text));

      setState(() {
        isLoading1=false;
      });
      _controller.animateTo(_selectedIndex += 1);
    }
  }
  Future<void> _addAadharInfoToDb() async {
    if (_areAadharFieldsEmpty()) {
      Get.snackbar("Error", "Please fill Correct details",
          titleText: Text("Error", style: TextStyle(color: Colors.red)),
          messageText: Text("Please fill Correct details",
              style: TextStyle(color: Colors.red)),
          backgroundColor: Colors.white);
    } else {
      // FIX: If already verified (DigiLocker), just save/update and move next
      if (aadharcardStatus == 'approved') {
        setState(() => isLoading1 = true);

        // Extract valid digits (handle masked XXXXXXXX1234)
        String cleanNumber = aadharCardNoController.text.replaceAll(RegExp(r'[^0-9]'), '');
        int aadharInt = int.tryParse(cleanNumber) ?? 0;

        await _dataController.uploadAadharCardDetails(
            aadharCardNameController.text,
            aadharInt,
            _selectedaadhardob != null ? DateFormat('yyyy-MM-dd').format(_selectedaadhardob!) : "",
            aadharlink!,
            aadharcardStatus
        );

        setState(() => isLoading1 = false);
        _controller.animateTo(_selectedIndex += 1);
      } else {
        // If not verified yet, start the legacy OTP flow
        callLambdaAPI();
      }
    }
  }
  Future<void> _addPanInfoToDb() async {
    if (_arePanFieldsEmpty()) {
      Get.snackbar("Error","Please fill Correct details",titleText: Text("Error",style: TextStyle(
          color: Colors.red
      ),), messageText: Text("Please fill Correct details",style: TextStyle(
          color: Colors.red
      ),),backgroundColor: Colors.white);
    } else {
      callLambdaAPI2();

    }
  }
  Future<void> _addDrivingInfoToDb() async {
    if (_areDrivingFieldsEmpty()) {
      Get.snackbar("Error","Please fill Correct details",titleText: Text("Error",style: TextStyle(
          color: Colors.red
      ),), messageText: Text("Please fill Correct details",style: TextStyle(
          color: Colors.red
      ),),backgroundColor: Colors.white);
    } else {
      callLambdaAPI4();

    }
  }
  Future<void> _addBankInfoToDb() async {
    if (_areBankProofFieldsEmpty()) {
      Get.snackbar("Error", "Please fill Correct details",
          titleText: Text("Error", style: TextStyle(color: Colors.red)),
          messageText: Text("Please fill Correct details",
              style: TextStyle(color: Colors.red)),
          backgroundColor: Colors.white);
    } else {
      // --- FIX: Navigate to Home if already verified ---
      if (bankverifyStatus == 'approved') {
        Get.offAll(() => HomePage()); // Removes back button so user can't return to onboarding
      } else {
        callLambdaAPI3();
      }
      // -----------------------------------------------
    }
  }

  bool _areOnBoardingFieldsEmpty() {
    // FIX: Removed mobileNoController checks because the field is hidden in the UI
    return firstNameController.text.isEmpty ||
        lastNameController.text.isEmpty ||
        cityNameController.text.isEmpty ||
        emailController.text.isEmpty ||
        isEmailValid(emailController.text) == false ||
        brandDropDown == "Select Brand" ||
        hubDropDown == "Select Hub" ||
        storeDropDown == "Select Store" ||
        teamLeaderDropDown == "Select Team Leader";
  }
  bool _areBasicDetailsFieldsEmpty() {
    return  genderDropDown=="Select Gender" ||
        nationalityDropDown=="Select Nationality" ||
        fatherNameController.text.isEmpty ||
        alternateNoController.text.isEmpty ||
        alternateContactNoController.text.isEmpty|| emergencyContactController.text.isEmpty||
        isMobileNumberValid(alternateNoController.text)==false||
        isMobileNumberValid(emergencyContactController.text)==false;
  }
  bool _areAddressFieldsEmpty() {
    return currentAddressController.text.isEmpty ||
        currentAddress2Controller.text.isEmpty ||
        googleAddressController.text.isEmpty ||
        streetAddressController.text.isEmpty ||
        cityAddressController.text.isEmpty ||
        stateAddressController.text.isEmpty|| landmarkAddressController.text.isEmpty|| pincodeAddressController.text.isEmpty || isSixDigitPincode(pincodeAddressController.text)==false||
        permanentAddressController.text.isEmpty ||
        permanentAddress1Controller.text.isEmpty ||
        googleAddress1Controller.text.isEmpty ||
        streetAddress1Controller.text.isEmpty ||
        cityAddress1Controller.text.isEmpty ||
        stateAddress1Controller.text.isEmpty|| landmarkAddress1Controller.text.isEmpty|| pincodeAddress1Controller.text.isEmpty||isSixDigitPincode(pincodeAddress1Controller.text)==false;
  }
  bool _areAadharFieldsEmpty() {
    // FIX: If verified by DigiLocker, relax the 12-digit requirement
    if (aadharcardStatus == 'approved') {
      return aadharCardNameController.text.isEmpty ||
          aadharlink == null ||
          aadharCardNoController.text.isEmpty;
    }

    // Default strict validation for manual entry
    return aadharCardNameController.text.isEmpty ||
        aadharlink == null ||
        aadharCardNoController.text.isEmpty ||
        isAadharNumber(aadharCardNoController.text) == false ||
        aadharCardNameController.text.replaceAll(' ', '').toLowerCase() !=
            (firstNameController.text.toLowerCase() +
                lastNameController.text.toLowerCase())
                .replaceAll(' ', '');
  }
  bool _arePanFieldsEmpty() {
    return panCardNameController.text.isEmpty ||panlink.isNull||
        panCardNoController.text.isEmpty||panCardNameController.text.replaceAll(' ', '').toLowerCase()!=(firstNameController.text.toLowerCase()+lastNameController.text.toLowerCase()).replaceAll(' ', '');
  }
  bool _areDrivingFieldsEmpty() {
    return drivingCardNameController.text.isEmpty ||drivinglink.isNull||
        drivingCardNoController.text.isEmpty;
  }
  bool _areBankProofFieldsEmpty() {
    return accountHolderNameController.text.isEmpty ||
        accountNoController.text.isEmpty ||        bankNameController.text.isEmpty ||bankProoflink.isNull||
        ifscCodeController.text.isEmpty ||
        bankBranchNameController.text.isEmpty||isNumericAccountNumber(accountNoController.text)==false;
  }
 Future<DateTime> _getDateFromUser() async {
    DateTime? pickerDate = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime(1970),
        lastDate: DateTime(2121));
    if (pickerDate != null) {
      return pickerDate;
    } else {

      print("It is null or somthing is wrong");
      return DateTime.now();
    }
  }
  void _addAddress(){
  permanentAddressController.text=currentAddressController.text;
  permanentAddress1Controller.text=currentAddress2Controller.text;
  googleAddress1Controller.text=googleAddressController.text;
  streetAddress1Controller.text=streetAddressController.text;
  cityAddress1Controller.text=streetAddressController.text;
  stateAddress1Controller.text=stateAddressController.text;
  landmarkAddress1Controller.text=landmarkAddressController.text;
  pincodeAddress1Controller.text=pincodeAddressController.text;
  }
  void _removeAddress(){
    permanentAddressController.text='';
    permanentAddress1Controller.text='';
    googleAddress1Controller.text='';
    streetAddress1Controller.text='';
    cityAddress1Controller.text='';
    stateAddress1Controller.text='';
    landmarkAddress1Controller.text='';
    pincodeAddress1Controller.text='';
  }
  InputDecoration getInputDecoration({required bool isEmpty,bool isemailvalid = true,bool ismobilevalid = true,
    bool ispinCodevalid = true,bool isaadharvalid = true,bool isaccountvalid = true}) {
    return InputDecoration(
      errorStyle: TextStyle(color: Colors.red),
      errorText: isemailvalid ? ismobilevalid? ispinCodevalid? isaadharvalid?isaccountvalid?null:"Invalid Account":"Invalid Aadhar":"Invalid PinCode":"Invalid Mobile":"Invalid email",
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: isEmpty ? Colors.red : Colors.black,
          width: 1.0, // Adjust border width as needed
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: Colors.grey, // Customize focused border color
          width: 1.0, // Adjust border width as needed
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: isEmpty ? Colors.red : Colors.grey,
          width: 1.0, // Adjust border width as needed
        ),
      ),
      filled: true,
      contentPadding: const EdgeInsets.all(8),
    );
  }
  BoxDecoration getBoxDecoration(bool isEmpty) {
    return BoxDecoration(
      border: Border.all(
        color: isEmpty ? Colors.red : Colors.grey,width: 1
      ),
      borderRadius: BorderRadius.circular(10)
    );
  }
  Widget _buildTab(String text, Color color) {
    return Tab(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal:25),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: color,width: 1)
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              color: Colors.black,
              fontSize: 18,
            ),
          ),
        ),
      ),
    );
  }
  bool isEmailValid(String email) {
    // Regular expression pattern for a valid email address
    final emailPattern = r'^[\w-]+(\.[\w-]+)*@([\w-]+\.)+[a-zA-Z]{2,7}$';
    final regExp = RegExp(emailPattern);

    return regExp.hasMatch(email);
  }
  bool isMobileNumberValid(String mobileNumber) {
    // Remove any non-digit characters (e.g., spaces, dashes)
    final cleanMobileNumber = mobileNumber.replaceAll(RegExp(r'[^0-9]'), '');

    // Check if the cleaned number has exactly 10 digits
    return cleanMobileNumber.length == 10;
  }
  bool isSixDigitPincode(String value) {
    // Check if the value is a 6-digit number using a regular expression
    return RegExp(r'^\d{6}$').hasMatch(value);
  }
  bool isAadharNumber(String value) {
    // Check if the value is a 12-digit number using a regular expression
    return RegExp(r'^\d{12}$').hasMatch(value);
  }
  bool isNumericAccountNumber(String value) {
    // Check if the value contains only digits
    return int.tryParse(value) != null;
  }
  Future<String> builddialog() async {
    var result = await Get.dialog<String>(
        WillPopScope(
          onWillPop: () async => true,
          child: AlertDialog(
            title: Text('Choose a language'.tr),
            content: SizedBox(
              width: 300, // Set a width that fits your design
              height: 100,
              child: ListView.separated(
                shrinkWrap: true,
                  itemBuilder: (context,index){
                    return Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: GestureDetector(
                          onTap: () async {
                            updatelanguage(locale[index]['locale']);
                            await updateShare(locale[index]['name']);
                          },
                          child: Text(locale[index]['name'])),
                    );
                  }, separatorBuilder: (context,index){
                return Divider(
                  color: Colors.grey.shade300,
                );
              }, itemCount: locale.length),
            ),
          ),
        ));
    return result ?? "";
  }
  Future<String> showOtpDialog() async {
    var result = await Get.dialog<String>(
      WillPopScope(
        onWillPop: () async => false,
        child: AlertDialog(
          icon: GestureDetector(
              onTap: (){
                Get.back();
              },
              child: Icon(Icons.clear)),
          title: Text("Enter OTP"),
          content: TextField(
            controller: otpController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: "OTP"),
          ),
          actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Obx(
                    () =>
              GestureDetector(
                onTap: (){
                  if(countController.seconds>0){

                  }else{
                    callLambdaAPI();
                    countController.startTimer(45);
                  }
                },

                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12,vertical: 10),
                  decoration: BoxDecoration(
                    color: countController.seconds>0? Colors.grey:Colors.blueAccent,
                    borderRadius: BorderRadius.circular(5)

                  ),

                child: Text("Resend",style: TextStyle(
                  color: Colors.white
                ),),
                ),
              ),
              ),
              Obx(
                    () => Text(
                  '${countController.seconds} sec',
                  style: TextStyle(fontSize: 20),
                ),
              ),
              GestureDetector(
                onTap: (){
                  callLambdaAPI1();
                  otpController.text="";
                  Get.back();
                },

                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12,vertical: 10),
                  decoration: BoxDecoration(
                      color: Colors.blueAccent,
                      borderRadius: BorderRadius.circular(5)
                  ),
                  child: Text("Submit",style: TextStyle(
                      color: Colors.white
                  ),),
                ),
              ),
            ],
          )
          ],
        ),
      ),
    );

    return result ?? ""; // Return an empty string if the result is null.
  }
  Future<String> showAadharDialog() async {
    // Close any existing snackbars to avoid context conflicts
    if (Get.isSnackbarOpen) {
      Get.closeCurrentSnackbar();
    }

    var result = await Get.dialog<String>(
      WillPopScope(
        onWillPop: () async => false,
        child: AlertDialog(
          title: Text("Is this Details Correct ?"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Name: $aadharname"),
              SizedBox(height: 5),
              Text("DOB: $dob"),
            ],
          ),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () {
                    // FIX: Use Navigator to close dialog safely
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                        color: Colors.grey,
                        borderRadius: BorderRadius.circular(5)),
                    child: Text("Cancel", style: TextStyle(color: Colors.white)),
                  ),
                ),
                GestureDetector(
                  onTap: () async {
                    // FIX: Close dialog first
                    Navigator.of(context).pop();

                    // Logic
                    aadharCardNameController.text = aadharname!;
                    // Ensure dob is not null/empty before parsing
                    if (dob != null && dob!.isNotEmpty) {
                      try {
                        _selectedaadhardob = DateTime.parse(dob!);
                        // Also updating other date variables as per your original logic
                        _selectedpandob = DateTime.parse(dob!);
                        _selecteddrivingdob = DateTime.parse(dob!);
                      } catch (e) {
                        print("Date parse error: $e");
                      }
                    }

                    aadharcardStatus = 'approved';

                    await _dataController.uploadAadharCardDetails(
                        aadharCardNameController.text,
                        int.parse(aadharCardNoController.text),
                        _selectedaadhardob != null ? DateFormat('yyyy-MM-dd').format(_selectedaadhardob!) : "",
                        aadharlink!,
                        aadharcardStatus);

                    Get.snackbar("Success", "Aadhar Card Data Save Successfully",
                        titleText: Text("Success",
                            style: TextStyle(color: Colors.green)),
                        messageText: Text("Aadhar Card Data Save Successfully",
                            style: TextStyle(color: Colors.green)),
                        backgroundColor: Colors.white);

                    if (mounted) {
                      setState(() {});
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                        color: Colors.blueAccent,
                        borderRadius: BorderRadius.circular(5)),
                    child: Text("Ok", style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
      barrierDismissible: false,
    );

    return result ?? "";
  }
  Future<String> showPanDialog() async {
    if (Get.isSnackbarOpen) {
      Get.closeCurrentSnackbar();
    }

    var result = await Get.dialog<String>(
      WillPopScope(
        onWillPop: () async => false,
        child: AlertDialog(
          title: Text("Is this Details Correct ?"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Name: $panname"),
            ],
          ),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () {
                    // FIX: Use Navigator
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                        color: Colors.grey,
                        borderRadius: BorderRadius.circular(5)),
                    child: Text("Cancel", style: TextStyle(color: Colors.white)),
                  ),
                ),
                GestureDetector(
                  onTap: () async {
                    // FIX: Close dialog first
                    Navigator.of(context).pop();

                    panCardNameController.text = panname!;
                    pancardStatus = 'approved';

                    await _dataController.uploadPancardDetails(
                        panCardNameController.text,
                        panCardNoController.text,
                        _selectedpandob != null ? DateFormat('yyyy-MM-dd').format(_selectedpandob!) : "",
                        panlink!,
                        pancardStatus);

                    Get.snackbar("Success", "PAN Card Data Save Successfully",
                        titleText: Text("Success",
                            style: TextStyle(color: Colors.green)),
                        messageText: Text("PAN Card Data Save Successfully",
                            style: TextStyle(color: Colors.green)),
                        backgroundColor: Colors.white);

                    if (mounted) {
                      setState(() {});
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                        color: Colors.blueAccent,
                        borderRadius: BorderRadius.circular(5)),
                    child: Text("Ok", style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
      barrierDismissible: false,
    );

    return result ?? "";
  }
  Future<String> showDLDialog() async {
    // FIX: Removed Get.closeCurrentSnackbar() to prevent LateInitializationError crash.
    // The dialog will simply open over the existing snackbar.

    var result = await Get.dialog<String>(
      WillPopScope(
        onWillPop: () async => false, // Prevent back button closing
        child: AlertDialog(
          title: Text("Is this Details Correct ?"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Name: $dlname"),
              SizedBox(height: 5),
              Text("DL Number: $dlnum"),
              SizedBox(height: 5),
              Text("DOB: $dldob"),
              SizedBox(height: 5),
              Text("Date of expiration: $dldoe"),
            ],
          ),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () {
                    // FIX: Use Navigator to close dialog safely
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                        color: Colors.grey,
                        borderRadius: BorderRadius.circular(5)),
                    child: Text("Cancel", style: TextStyle(color: Colors.white)),
                  ),
                ),
                GestureDetector(
                  onTap: () async {
                    // FIX: Close dialog FIRST using Navigator
                    Navigator.of(context).pop();

                    drivingCardNameController.text = dlname!;
                    drivingCardNoController.text = dlnum!;

                    try {
                      if (dldob != null) _selecteddrivingdob = DateTime.parse(dldob!);
                      if (dldoe != null) _selecteddrivingexpiredob = DateTime.parse(dldoe!);
                    } catch (e) {
                      print("Date Parsing Error: $e");
                    }

                    // FIX: Changed to lowercase 'approved' to match UI checks
                    drivinglicenceStatus = 'approved';

                    if (mounted) {
                      setState(() {
                        isLoading1 = true;
                      });
                    }

                    await _dataController.uploadDrivingLicenseDetails(
                        drivingCardNameController.text,
                        drivingCardNoController.text,
                        _selecteddrivingdob != null ? DateFormat('yyyy-MM-dd').format(_selecteddrivingdob!) : "",
                        _selecteddrivingexpiredob != null ? DateFormat('yyyy-MM-dd').format(_selecteddrivingexpiredob!) : "",
                        drivinglink ?? "verified_via_api", // FIX: Handle null image
                        drivinglicenceStatus);

                    // Add Success Snackbar so user knows it verified
                    Get.snackbar("Success", "Driving License Verified & Saved",
                        backgroundColor: Colors.green, colorText: Colors.white);

                    if (mounted) {
                      setState(() {
                        isLoading1 = false;
                        _controller.animateTo(_selectedIndex += 1);
                      });
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                        color: Colors.blueAccent,
                        borderRadius: BorderRadius.circular(5)),
                    child: Text("Ok", style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
      barrierDismissible: false,
    );

    return result ?? "";
  }


  Future<String> showBankDialog() async {
    if (Get.isSnackbarOpen) {
      Get.closeCurrentSnackbar();
    }

    var result = await Get.dialog<String>(
      WillPopScope(
        onWillPop: () async => false,
        child: AlertDialog(
          title: Text("Is this Details Correct ?"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Name: $accountholdername"),
              SizedBox(height: 8),
              Text("Bank Name: $bankname"),
              SizedBox(height: 8),
              Text("Branch Name: $branchname"),
            ],
          ),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                        color: Colors.grey,
                        borderRadius: BorderRadius.circular(5)),
                    child: Text("Cancel", style: TextStyle(color: Colors.white)),
                  ),
                ),
                GestureDetector(
                  // --- FIX: Add Navigation Logic Here ---
                  onTap: () async {
                    // 1. Close dialog
                    Navigator.of(context).pop();

                    // 2. Set Data
                    accountHolderNameController.text = accountholdername!;
                    bankNameController.text = bankname!;
                    bankBranchNameController.text = branchname!;
                    bankverifyStatus = 'approved';

                    // 3. Save to Database
                    await _dataController.uploadRidersBankDetails(
                        accountHolderNameController.text,
                        int.parse(accountNoController.text),
                        bankNameController.text,
                        ifscCodeController.text,
                        bankBranchNameController.text,
                        bankProoflink!,
                        bankverifyStatus);

                    Get.snackbar("Success", "Welcome to WhizzEV!",
                        backgroundColor: Colors.green, colorText: Colors.white);

                    // 4. Navigate to Home Screen (Clear history)
                    Get.offAll(() => HomePage());
                  },
                  // --------------------------------------
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                        color: Colors.blueAccent,
                        borderRadius: BorderRadius.circular(5)),
                    child: Text("Ok", style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
      barrierDismissible: false,
    );

    return result ?? "";
  }


  Future<void> callLambdaAPI() async {
    isaadhar=true;
    setState(() {

    });
    final String apiUrl =
        'https://wktvidcreg.execute-api.ap-south-1.amazonaws.com/default/aadhar-verify-otp-api';
if(aadharCardNoController.text.isEmpty||isAadharNumber(aadharCardNoController.text)==false){
  Get.snackbar("Error","Please fill Correct details",titleText: Text("Error",style: TextStyle(
      color: Colors.red
  ),), messageText: Text("Please fill Correct details",style: TextStyle(
      color: Colors.red
  ),),backgroundColor: Colors.white);
  isaadhar=false;
  setState(() {

  });
}else{
  final Map<String, dynamic> requestBody = {
    "id_number": aadharCardNoController.text,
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

        // Parse and process the response JSON
        final jsonResponse = json.decode(response.body);
        print('API Response: $jsonResponse');
        final jsonResponse1 = json.decode(jsonResponse);
        print(jsonResponse1.runtimeType);
        if (jsonResponse1.containsKey('data')) {
          final data = jsonResponse1['data'];
          if (data is Map && data.containsKey('client_id')) {
            clientid = data['client_id'];
            print('Client ID: $clientid');
          } else {
            print('Client ID not found in the data field of the response.');
            Get.snackbar("Error","Client ID not found in the data field of the response",titleText: Text("Error",style: TextStyle(
                color: Colors.red
            ),), messageText: Text("Client ID not found in the data field of the response",style: TextStyle(
                color: Colors.red
            ),),backgroundColor: Colors.white);
          }
        } else {
          print('Data field not found in the response.');
          Get.snackbar("Error","Data field not found in the response.",titleText: Text("Error",style: TextStyle(
              color: Colors.red
          ),), messageText: Text("Data field not found in the response.",style: TextStyle(
              color: Colors.red
          ),),backgroundColor: Colors.white);
        }
          Get.snackbar("Success","Otp Sent Sucessfully",titleText: Text("Success",style: TextStyle(
              color: Colors.green
          ),), messageText: Text("Otp Sent Sucessfully",style: TextStyle(
              color: Colors.green
          ),),backgroundColor: Colors.white);
        isaadhar=false;
        setState(() {

        });
        countController.startTimer(45);
        showOtpDialog();
          // Continue with other processing as needed
        // Request was successful
      print('API Response: ${response.body}');
    } else if(response.statusCode == 422){
      // Request failed with an error status code
      print('API Request failed with status code ${response.statusCode}');
      print('Response Body: ${response.body}');
      Get.snackbar("Error","Please fill Correct Aadhar No",titleText: Text("Error",style: TextStyle(
          color: Colors.red
      ),), messageText: Text("Please fill Correct Aadhar No",style: TextStyle(
          color: Colors.red
      ),),backgroundColor: Colors.white);
      isaadhar=false;
      setState(() {

      });
    }else if(response.statusCode == 429){
      print('API Request failed with status code ${response.statusCode}');
      print('Response Body: ${response.body}');
      Get.snackbar("Reach Limit error","Try Again after some time",titleText: Text("Reach Limit error",style: TextStyle(
          color: Colors.red
      ),), messageText: Text("Try Again after some time",style: TextStyle(
          color: Colors.red
      ),),backgroundColor: Colors.white);
      isaadhar=false;
      setState(() {

      });
    }else{
      final jsonResponse = json.decode(response.body);
      print('API Response: $jsonResponse');
      final jsonResponse1 = json.decode(jsonResponse);
      print(jsonResponse1.runtimeType);
      if (jsonResponse1.containsKey('data')) {
        final data = jsonResponse1['data'];
        if (data is Map && data.containsKey('client_id')) {
          clientid = data['client_id'];
          print('Client ID: $clientid');
        } else {
          print('Client ID not found in the data field of the response.');
          Get.snackbar("Error","Client ID not found in the data field of the response.",titleText: Text("Error",style: TextStyle(
              color: Colors.red
          ),), messageText: Text("Client ID not found in the data field of the response.",style: TextStyle(
              color: Colors.red
          ),),backgroundColor: Colors.white);
        }
      } else {
        print('Data field not found in the response.');
        Get.snackbar("Error","Data field not found in the response.",titleText: Text("Error",style: TextStyle(
            color: Colors.red
        ),), messageText: Text("Data field not found in the response.",style: TextStyle(
            color: Colors.red
        ),),backgroundColor: Colors.white);
      }
      Get.snackbar("Success","Otp Sent Sucessfully",titleText: Text("Success",style: TextStyle(
          color: Colors.green
      ),), messageText: Text("Otp Sent Sucessfully",style: TextStyle(
          color: Colors.green
      ),),backgroundColor: Colors.white);
      isaadhar=false;
      setState(() {

      });
      countController.startTimer(45);
      showOtpDialog();
      // Continue with other processing as needed
      // Request was successful
      print('API Response: ${response.body}');
    }
  } catch (e) {
    // An error occurred while making the request
    print('API Request Error: $e');
    Get.snackbar("Error","$e",titleText: Text("Error",style: TextStyle(
        color: Colors.red
    ),), messageText: Text("$e",style: TextStyle(
        color: Colors.red
    ),),backgroundColor: Colors.white);
    isaadhar=false;
    setState(() {

    });
  }
}
    // Define the request body as a JSON object



  }
  Future<void> callLambdaAPI1() async {
    final String apiUrl =
        'https://v7lu57v62j.execute-api.ap-south-1.amazonaws.com/default/aadhar-otp-submit-api';
    if(otpController.text.isEmpty){
      Get.snackbar("Error","Please Enter Otp",titleText: Text("Error",style: TextStyle(
          color: Colors.red
      ),), messageText: Text("Please Enter Otp",style: TextStyle(
          color: Colors.red
      ),),backgroundColor: Colors.white);
    }else{
      final Map<String, dynamic> requestBody = {
        "client_id": clientid,
        "otp": otpController.text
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

          // Parse and process the response JSON
          final jsonResponse = json.decode(response.body);
          print('API Response: $jsonResponse');
          Get.snackbar("Success","Verified Sucessfully",titleText: Text("Success",style: TextStyle(
              color: Colors.green
          ),), messageText: Text("Verified Sucessfully",style: TextStyle(
              color: Colors.green
          ),),backgroundColor: Colors.white);
          countController.startTimer(0);
          final jsonResponse1 = json.decode(jsonResponse);
          print(jsonResponse1.runtimeType);
          if (jsonResponse1.containsKey('data')) {
            final data = jsonResponse1['data'];
            if (data is Map && data.containsKey('full_name')) {
              aadharname = data['full_name'];
              print('Client ID: $aadharname');
              dob = data['dob'];
              print('dob: $dob');
            } else {
              print('Client ID not found in the data field of the response.');
              Get.snackbar("Error","Client ID not found in the data field of the response",titleText: Text("Error",style: TextStyle(
                  color: Colors.red
              ),), messageText: Text("Client ID not found in the data field of the response",style: TextStyle(
                  color: Colors.red
              ),),backgroundColor: Colors.white);
            }
          } else {
            print('Data field not found in the response.');
            Get.snackbar("Error","Data field not found in the response",titleText: Text("Error",style: TextStyle(
                color: Colors.red
            ),), messageText: Text("Data field not found in the response",style: TextStyle(
                color: Colors.red
            ),),backgroundColor: Colors.white);
          }
          showAadharDialog();

          // Continue with other processing as needed
          // Request was successful
          print('API Response: ${response.body}');
        } else if (response.statusCode == 500){
          // Request failed with an error status code
          print('API Request failed with status code ${response.statusCode}');
          print('Response Body: ${response.body}');
          Get.snackbar("Error","Please Regenerate Otp",titleText: Text("Error",style: TextStyle(
              color: Colors.red
          ),), messageText: Text("Please Regenerate Otp",style: TextStyle(
              color: Colors.red
          ),),backgroundColor: Colors.white);
        }else{
          print('API Request failed with status code ${response.statusCode}');
          print('Response Body: ${response.body}');
          Get.snackbar("Error","Wrong Otp",titleText: Text("Error",style: TextStyle(
              color: Colors.red
          ),), messageText: Text("Wrong Otp",style: TextStyle(
              color: Colors.red
          ),),backgroundColor: Colors.white);
        }
      } catch (e) {
        // An error occurred while making the request
        print('API Request Error: $e');
        Get.snackbar("Error","$e",titleText: Text("Error",style: TextStyle(
            color: Colors.red
        ),), messageText: Text("$e",style: TextStyle(
            color: Colors.red
        ),),backgroundColor: Colors.white);
      }
    }
    // Define the request body as a JSON object



  }
  Future<void> callLambdaAPI2() async {
  ispan=true;
  setState(() {

  });
    final String apiUrl =
        'https://wlkt1g9sqc.execute-api.ap-south-1.amazonaws.com/default/pan-verify-api';
    if(panCardNoController.text.isEmpty){
      Get.snackbar("Error","Please fill Correct details",titleText: Text("Error",style: TextStyle(
          color: Colors.red
      ),), messageText: Text("Please fill Correct details",style: TextStyle(
          color: Colors.red
      ),),backgroundColor: Colors.white);
      ispan=false;
      setState(() {

      });
    }else{
      final Map<String, dynamic> requestBody = {

        "id_number": panCardNoController.text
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

          // Parse and process the response JSON
          final jsonResponse = json.decode(response.body);
          print('API Response: $jsonResponse');
          Get.snackbar("Success","Verified Sucessfully",titleText: Text("Success",style: TextStyle(
              color: Colors.green
          ),), messageText: Text("Verified Sucessfully",style: TextStyle(
              color: Colors.green
          ),),backgroundColor: Colors.white);

          final jsonResponse1 = json.decode(jsonResponse);
          print(jsonResponse1.runtimeType);
          if (jsonResponse1.containsKey('data')) {
            final data = jsonResponse1['data'];
            if (data is Map && data.containsKey('full_name')) {
              panname = data['full_name'];
              print('Client ID: $aadharname');
            } else {
              print('Client ID not found in the data field of the response.');
              Get.snackbar("Error","Client ID not found in the data field of the response",titleText: Text("Error",style: TextStyle(
                  color: Colors.red
              ),), messageText: Text("Client ID not found in the data field of the response",style: TextStyle(
                  color: Colors.red
              ),),backgroundColor: Colors.white);
            }
          } else {
            print('Data field not found in the response.');
            Get.snackbar("Error","Data field not found in the response",titleText: Text("Error",style: TextStyle(
                color: Colors.red
            ),), messageText: Text("Data field not found in the response",style: TextStyle(
                color: Colors.red
            ),),backgroundColor: Colors.white);
          }
          showPanDialog();
          ispan=false;
          setState(() {

          });
          // Continue with other processing as needed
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
          ispan=false;
          setState(() {

          });
        }
      } catch (e) {
        // An error occurred while making the request
        print('API Request Error: $e');
        Get.snackbar("Error","$e",titleText: Text("Error",style: TextStyle(
            color: Colors.red
        ),), messageText: Text("$e",style: TextStyle(
            color: Colors.red
        ),),backgroundColor: Colors.white);
        ispan=false;
        setState(() {

        });
      }
    }
    // Define the request body as a JSON object



  }
  Future<void> callLambdaAPI3() async {
  isbank=true;
  setState(() {

  });
    final String apiUrl =
        'https://cqy3wpe2s7.execute-api.ap-south-1.amazonaws.com/default/bank-verify-api';
    if(accountNoController.text.isEmpty ||ifscCodeController.text.isEmpty ||isNumericAccountNumber(accountNoController.text)==false){
      Get.snackbar("Error","Please fill Correct details",titleText: Text("Error",style: TextStyle(
          color: Colors.red
      ),), messageText: Text("Please fill Correct details",style: TextStyle(
          color: Colors.red
      ),),backgroundColor: Colors.white);
      isbank=false;
      setState(() {
      });
    }else{
      final Map<String, dynamic> requestBody = {
        "id_number": accountNoController.text,
        "ifsc": ifscCodeController.text,
        "ifsc_details": true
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

          // Parse and process the response JSON
          final jsonResponse = json.decode(response.body);
          print('API Response: $jsonResponse');
          Get.snackbar("Success","Verified Sucessfully",titleText: Text("Success",style: TextStyle(
              color: Colors.green
          ),), messageText: Text("Verified Sucessfully",style: TextStyle(
              color: Colors.green
          ),),backgroundColor: Colors.white);
          // Continue with other processing as needed
          // Request was successful
          final jsonResponse1 = json.decode(jsonResponse);
          print(jsonResponse1.runtimeType);
          if (jsonResponse1.containsKey('data')) {
            final data = jsonResponse1['data'];
            if (data is Map && data.containsKey('full_name')) {
              accountholdername = data['full_name'];
              bankname=data['ifsc_details']['bank_name'];
              branchname=data['ifsc_details']['branch'];
              print('Client ID: $aadharname');
            } else {
              print('Client ID not found in the data field of the response.');
              Get.snackbar("Error","Client ID not found in the data field of the response",titleText: Text("Error",style: TextStyle(
                  color: Colors.red
              ),), messageText: Text("Client ID not found in the data field of the response",style: TextStyle(
                  color: Colors.red
              ),),backgroundColor: Colors.white);
            }
          } else {
            print('Data field not found in the response.');
            Get.snackbar("Error","Data field not found in the response",titleText: Text("Error",style: TextStyle(
                color: Colors.red
            ),), messageText: Text("Data field not found in the response",style: TextStyle(
                color: Colors.red
            ),),backgroundColor: Colors.white);
          }
          showBankDialog();
          isbank=false;
          setState(() {
          });

          print('API Response: ${response.body}');
        } else if (response.statusCode == 422){
          // Request failed with an error status code
          print('API Request failed with status code ${response.statusCode}');
          print('Response Body: ${response.body}');
          Get.snackbar("Error","Please fill Correct details",titleText: Text("Error",style: TextStyle(
              color: Colors.red
          ),), messageText: Text("Please fill Correct details",style: TextStyle(
              color: Colors.red
          ),),backgroundColor: Colors.white);
          isbank=false;
          setState(() {
          });

        }else{
          print('API Request failed with status code ${response.statusCode}');
          print('Response Body: ${response.body}');
          Get.snackbar("Error","Please Try Again later",titleText: Text("Error",style: TextStyle(
              color: Colors.red
          ),), messageText: Text("Please Try Again later",style: TextStyle(
              color: Colors.red
          ),),backgroundColor: Colors.white);
          isbank=false;
          setState(() {
          });

        }
      } catch (e) {
        // An error occurred while making the request
        print('API Request Error: $e');
        Get.snackbar("Error","$e",titleText: Text("Error",style: TextStyle(
            color: Colors.red
        ),), messageText: Text("$e",style: TextStyle(
            color: Colors.red
        ),),backgroundColor: Colors.white);
        isbank=false;
        setState(() {
        });

      }
    }
    // Define the request body as a JSON object



  }
  Future<void> callLambdaAPI4() async {
    isDL=true;
    setState(() {

    });
    final String apiUrl =
        'https://kyc-api.surepass.io/api/v1/driving-license/driving-license';
    if(drivingCardNoController.text.isEmpty){
      Get.snackbar("Error","Please fill Correct details",titleText: Text("Error",style: TextStyle(
          color: Colors.red
      ),), messageText: Text("Please fill Correct details",style: TextStyle(
          color: Colors.red
      ),),backgroundColor: Colors.white);
      isDL=false;
      setState(() {

      });
    }else{
      print(DateFormat("yyyy-MM-dd").format(_selecteddrivingdob!));
      print(drivingCardNoController.text);
      final Map<String, dynamic> requestBody = {

        "id_number": drivingCardNoController.text,
        "dob": DateFormat("yyyy-MM-dd").format(_selecteddrivingdob!).toString()
      };
      try {
        final response = await http.post(
          Uri.parse(apiUrl),
          headers: <String, String>{
            "Authorization": "Bearer eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJmcmVzaCI6ZmFsc2UsImlhdCI6MTY5NzUzNTY4MywianRpIjoiMTllMWMxMWQtZDMxMC00YjM3LTk1NDItYzdmZDZjNmRiMTJmIiwidHlwZSI6ImFjY2VzcyIsImlkZW50aXR5IjoiZGV2LndoaXp6ZXZAc3VyZXBhc3MuaW8iLCJuYmYiOjE2OTc1MzU2ODMsImV4cCI6MjAxMjg5NTY4MywidXNlcl9jbGFpbXMiOnsic2NvcGVzIjpbIndhbGxldCJdfX0.dOoOwfExn9gmySi4jmICE1SX0aPYnet6WmPu7Ypz8pM",
            'Content-Type': 'application/json; charset=UTF-8',
          },
          body: jsonEncode(requestBody),
        );

        if (response.statusCode == 200) {

          // Parse and process the response JSON
          final jsonResponse = json.decode(response.body);
          print('API Response: $jsonResponse');
          Get.snackbar("Success","Verified Sucessfully",titleText: Text("Success",style: TextStyle(
              color: Colors.green
          ),), messageText: Text("Verified Sucessfully",style: TextStyle(
              color: Colors.green
          ),),backgroundColor: Colors.white);

          final jsonResponse1 = jsonResponse;
          print(jsonResponse1);
          if (jsonResponse1.containsKey('data')) {
            final data = jsonResponse1['data'];
            if (data is Map && data.containsKey('name')) {
              dlname = data['name'];
              dlnum = data['license_number'];
              dldob = data['dob'];
              dldoe = data['doe'];
              print(dldoe);
            } else {
              print('Client ID not found in the data field of the response.');
              Get.snackbar("Error","Client ID not found in the data field of the response",titleText: Text("Error",style: TextStyle(
                  color: Colors.red
              ),), messageText: Text("Client ID not found in the data field of the response",style: TextStyle(
                  color: Colors.red
              ),),backgroundColor: Colors.white);
            }
          } else {
            print('Data field not found in the response.');
            Get.snackbar("Error","Data field not found in the response",titleText: Text("Error",style: TextStyle(
                color: Colors.red
            ),), messageText: Text("Data field not found in the response",style: TextStyle(
                color: Colors.red
            ),),backgroundColor: Colors.white);
          }
          showDLDialog();
          isDL=false;
          setState(() {

          });
          // Continue with other processing as needed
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
          isDL=false;
          setState(() {

          });
        }
      } catch (e) {
        // An error occurred while making the request
        print('API Request Error: $e');
        Get.snackbar("Error","$e",titleText: Text("Error",style: TextStyle(
            color: Colors.red
        ),), messageText: Text("$e",style: TextStyle(
            color: Colors.red
        ),),backgroundColor: Colors.white);
        isDL=false;
        setState(() {

        });
      }
    }
    // Define the request body as a JSON object



  }

}
