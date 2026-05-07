import 'dart:isolate';
import 'dart:ui';

import 'package:amplify_auth_cognito/amplify_auth_cognito.dart';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:amplify_storage_s3/amplify_storage_s3.dart';
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:face_camera/face_camera.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:whizz_ev/amplifyconfiguration.dart';
import 'package:whizz_ev/firebase_options.dart';
import 'package:whizz_ev/localString.dart';

import 'package:whizz_ev/screens/splash_Screen.dart';
import 'package:whizz_ev/services/notification.dart';

const String portName = 'notification_send_port';
/// The [SharedPreferences] key to access the alarm fire count.
const String countKey = 'count';

/// The name associated with the UI isolate's [SendPort].
const String isolateName = 'isolate';

/// A port used to communicate from a background isolate to the UI isolate.
ReceivePort port = ReceivePort();
bool? language;
/// Global [SharedPreferences] object.

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // NotificationService notifyHelper = NotificationService();
  // await NotificationService.initializeService();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,

  );
  await FirebaseAppCheck.instance.activate(
    // You can also use a `ReCaptchaEnterpriseProvider` provider instance as an
    // argument for `webProvider`
    webProvider: ReCaptchaV3Provider('recaptcha-v3-site-key'),
    // Default provider for Android is the Play Integrity provider. You can use the "AndroidProvider" enum to choose
    // your preferred provider. Choose from:
    // 1. Debug provider
    // 2. Safety Net provider
    // 3. Play Integrity provider
    androidProvider: AndroidProvider.debug,
    // Default provider for iOS/macOS is the Device Check provider. You can use the "AppleProvider" enum to choose
    // your preferred provider. Choose from:
    // 1. Debug provider
    // 2. Device Check provider
    // 3. App Attest provider
    // 4. App Attest provider with fallback to Device Check provider (App Attest provider is only available on iOS 14.0+, macOS 14.0+)
    appleProvider: AppleProvider.appAttest,
  );
  print("android ${DefaultFirebaseOptions.currentPlatform}");
  await FaceCamera.initialize();

  await NotificationService.configureLocalTimeZone();
  IsolateNameServer.registerPortWithName(
    port.sendPort,
    isolateName,
  );
  prefs = await SharedPreferences.getInstance();
  if (!prefs!.containsKey(countKey)) {
    await prefs!.setInt(countKey, 0);
  }
  language = prefs?.getBool('language') ?? true;
  AndroidAlarmManager.initialize();
  await _configureAmplify();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge, overlays: [SystemUiOverlay.top]);
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
    statusBarColor: Colors.transparent, // Make the status bar transparent
    systemNavigationBarColor: Color(0xFF728adf), // Set the color of the system navigation bar
    systemNavigationBarIconBrightness: Brightness.light, // Set the color of the system navigation bar icons
  ));
  runApp( MyApp());
}

Future<void>  _configureAmplify() async{
  if (!Amplify.isConfigured) {
  try {
    final storage = AmplifyStorageS3();
    final auth = AmplifyAuthCognito();
    await Amplify.addPlugins([storage, auth]);
// call Amplify.configure to use the initialized categories in your app
  await Amplify.configure(amplifyconfig);
  } on Exception catch (e) {
    safePrint('An error occurred configuring Amplify: $e');
  }
  }
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      translations: LocalString(),
      locale: language==true?Locale('en','US'):Locale('hi','IN'),
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light().copyWith( // Use light theme
        scaffoldBackgroundColor: Colors.white, // Set scaffold background to transparent
        // Change the primary swatch to your preferred color
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white, // Set text field background color to white
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          shadowColor: Colors.transparent,// Make app bar transparent
          // elevation: 0,
        ),
      ),
home: SplashScreen(),
    );
  }
}

