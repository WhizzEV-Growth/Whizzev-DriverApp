import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:developer' as developer;
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart'as http;
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:whizz_ev/constants.dart';
const String isolateName = 'isolate';

int id = 0;
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();

/// Streams are created so that app can respond to notification-related events
/// since the plugin is initialised in the `main` function
final StreamController<ReceivedNotification> didReceiveLocalNotificationStream =
StreamController<ReceivedNotification>.broadcast();

final StreamController<String?> selectNotificationStream =
StreamController<String?>.broadcast();

const MethodChannel platform =
MethodChannel('dexterx.dev/flutter_local_notifications_example');

const String portName = 'notification_send_port';
SharedPreferences? prefs;

class ReceivedNotification {
  ReceivedNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.payload,
  });

  final int id;
  final String? title;
  final String? body;
  final String? payload;
}

String? selectedNotificationPayload;

/// A notification action which triggers a url launch event
const String urlLaunchActionId = 'id_1';

/// A notification action which triggers a App navigation event
const String navigationActionId = 'id_3';

/// Defines a iOS/MacOS notification category for text input actions.
const String darwinNotificationCategoryText = 'textCategory';

/// Defines a iOS/MacOS notification category for plain actions.
const String darwinNotificationCategoryPlain = 'plainCategory';
const notificationChannelId = 'my_foreground';

// this will be used for notification id, So you can update your custom notification with this id.
const notificationId = 888;
String uniqueId="";
@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse notificationResponse) {
  // ignore: avoid_print
  print('notification(${notificationResponse.id}) action tapped: '
      '${notificationResponse.actionId} with'
      ' payload: ${notificationResponse.payload}');
  if (notificationResponse.input?.isNotEmpty ?? false) {
    // ignore: avoid_print
    print(
        'notification action tapped with input: ${notificationResponse.input}');
  }
}

class NotificationService {
  static SendPort? uiSendPort;

  // The callback for our alarm
  @pragma('vm:entry-point')
  static Future<void> callback() async {
    await Firebase.initializeApp();
    await configureLocalTimeZone();
    developer.log('Alarm fired!');
    await zonedScheduleNotification('Attendance time','Morning Attendance Time');
    await storeNotificationData(
        'Attendance',
        'Morning Attendance time',
        DateTime.now());
    // Get the previous cached count and increment it.
    // final prefs = await SharedPreferences.getInstance();
    // final currentCount = prefs.getInt(countKey) ?? 0;
    // await prefs.setInt(countKey, currentCount + 1);

    // This will be null if we're running in the background.
    uiSendPort ??= IsolateNameServer.lookupPortByName(isolateName);
    uiSendPort?.send(null);


  }

  @pragma('vm:entry-point')
  static Future<void> callback1() async {
    await Firebase.initializeApp();
    await configureLocalTimeZone();
    developer.log('Alarm fired!');
    await zonedScheduleNotification('Attendance time','Evening Attendance Time');
    await storeNotificationData(
        'Attendance',
        'Evening Attendance time',
        DateTime.now());
    // Get the previous cached count and increment it.
    // final prefs = await SharedPreferences.getInstance();
    // final currentCount = prefs.getInt(countKey) ?? 0;
    // await prefs.setInt(countKey, currentCount + 1);

    // This will be null if we're running in the background.
    uiSendPort ??= IsolateNameServer.lookupPortByName(isolateName);
    uiSendPort?.send(null);


  }
  // static Future<void> zonedScheduleNotification() async {
  //   await flutterLocalNotificationsPlugin.zonedSchedule(
  //       0,
  //       'Attendance',
  //       'Morning Attendance time',
  //       tz.TZDateTime,
  //       const NotificationDetails(
  //           android: AndroidNotificationDetails(
  //               'your channel id', 'your channel name',
  //               channelDescription: 'your channel description')),
  //       androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
  //       uiLocalNotificationDateInterpretation:
  //       UILocalNotificationDateInterpretation.absoluteTime);
  // }
  // static Future<void> scheduleDailyTenAMNotification() async {
  //   DateTime now = DateTime.now();
  //
  //   // Create a DateTime object for today at 3 PM
  //   DateTime alarmTime = DateTime(now.year, now.month, now.day, 10,0);
  //   print(alarmTime);// 3 PM
  //
  //   await AndroidAlarmManager.periodic(
  //       Duration(days: 1),
  //     // Ensure we have a unique alarm ID.
  //     Random().nextInt(pow(2, 31) as int),
  //     callback,
  //     startAt: alarmTime,
  //     exact: true,
  //     wakeup: true,
  //     rescheduleOnReboot: true
  //   );
  //
  // }
  // static Future<void> scheduleDailyTenPMNotification() async {
  //   DateTime now = DateTime.now();
  //
  //   // Create a DateTime object for today at 3 PM
  //   DateTime alarmTime = DateTime(now.year, now.month, now.day, 22,0);
  //   print(alarmTime);// 3 PM
  //
  //   await AndroidAlarmManager.periodic(
  //       Duration(days: 1),
  //       // Ensure we have a unique alarm ID.
  //       Random().nextInt(pow(2, 31) as int),
  //       callback,
  //       startAt: alarmTime,
  //       exact: true,
  //       wakeup: true,
  //       rescheduleOnReboot: true
  //   );
  //
  // }
  static Future<void> zonedScheduleNotification(String title ,String body) async {
    await flutterLocalNotificationsPlugin.zonedSchedule(
        0,
        title,
        body,
        tz.TZDateTime.now(tz.local).add(const Duration(seconds: 1)),
        const NotificationDetails(
            android: AndroidNotificationDetails(
                'your channel id', 'your channel name',
                channelDescription: 'your channel description',
                priority: Priority.high,
                playSound: true,
                enableVibration: true,
                sound: RawResourceAndroidNotificationSound('notify'),
                importance: Importance.high
            )),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle);
  }
  static Future<Uint8List> _getByteArrayFromUrl(String url) async {
    final http.Response response = await http.get(Uri.parse(url));
    return response.bodyBytes;
  }
  static Future<void> showBigPictureNotificationURL(String title ,String body,String imgurl) async {
    // final ByteArrayAndroidBitmap largeIcon = ByteArrayAndroidBitmap(
    //     await _getByteArrayFromUrl(iconurl));
    final ByteArrayAndroidBitmap bigPicture = ByteArrayAndroidBitmap(
        await _getByteArrayFromUrl(imgurl));

    final BigPictureStyleInformation bigPictureStyleInformation =
    BigPictureStyleInformation(bigPicture,
        // largeIcon: largeIcon,
        contentTitle: title,
        htmlFormatContentTitle: true,
        summaryText: body,
        htmlFormatSummaryText: true);
    final AndroidNotificationDetails androidNotificationDetails =
    AndroidNotificationDetails(
        'big text channel id', 'big text channel name',
        channelDescription: 'big text channel description',
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        sound:  RawResourceAndroidNotificationSound('notify'),
        importance: Importance.high,
        styleInformation: bigPictureStyleInformation);
    final NotificationDetails notificationDetails =
    NotificationDetails(android: androidNotificationDetails);
    await flutterLocalNotificationsPlugin.show(
        id++, title, body, notificationDetails);
  }
  static  Future<void> scheduleDailyTenAMNotification() async {
    await flutterLocalNotificationsPlugin.zonedSchedule(
        0,
        'Attendance',
        'Morning Attendance time',
        _nextInstanceOfTenAM(),
        const NotificationDetails(
          android: AndroidNotificationDetails('daily notification channel id',
              'daily notification channel name',
              channelDescription: 'daily notification description'),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time);
  }
  static tz.TZDateTime _nextInstanceOfTenAM() {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate =
    tz.TZDateTime(tz.local, now.year, now.month, now.day,10,0);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }
  static  Future<void> scheduleDailyTenPMNotification() async {
    await flutterLocalNotificationsPlugin.zonedSchedule(
        0,
        'Attendance',
        'Evening Attendance time',
        _nextInstanceOfTenPM(),
        const NotificationDetails(
          android: AndroidNotificationDetails('daily notification channel id',
              'daily notification channel name',
              channelDescription: 'daily notification description'),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time);
  }
  static tz.TZDateTime _nextInstanceOfTenPM() {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate =
    tz.TZDateTime(tz.local, now.year, now.month, now.day, 22,0);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  static String generateCharacterUniqueId(String phoneNumber, String additionalChars) {
    // Remove any non-numeric characters from the phone number
    String cleanedPhoneNumber = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');



    // Combine phone number and additional characters
    String combinedData = '$cleanedPhoneNumber$additionalChars';



    // Hash the combined data using a simple hash function
    double hash = 0;
    for (int i = 0; i < combinedData.length; i++) {
      hash = 31 * hash + combinedData.codeUnitAt(i);
    }
    // Convert the hash to a string
    String id = hash.toStringAsExponential();



    return id;
  }
  static Future<void> storeNotificationData(
      String title, String body, DateTime scheduledDate) async {
    String phoneNumber = firebaseAuth.currentUser!.phoneNumber.toString().substring(3);

    String additionalChars = "whizz-ev";
    uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
    print(uniqueId);



    await FirebaseFirestore.instance.collection('rider').doc(uniqueId).collection('notifications').add({
      'title': title,
      'body': body,
      'scheduledTime': scheduledDate.toLocal().toString(), // Store the scheduled time
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> configureLocalTimeZone() async {
    if (kIsWeb || Platform.isLinux) {
      return;
    }
    tz.initializeTimeZones();

    // --- THIS IS THE FINAL FIX (TimezoneInfo) ---
    // The correct property for getting the IANA name string is 'identifier'.
    final TimezoneInfo timeZoneInfo = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timeZoneInfo.identifier));
    // --- END OF FINAL FIX (TimezoneInfo) ---

    final NotificationAppLaunchDetails? notificationAppLaunchDetails = !kIsWeb &&
        Platform.isLinux
        ? null
        : await flutterLocalNotificationsPlugin.getNotificationAppLaunchDetails();

    if (notificationAppLaunchDetails?.didNotificationLaunchApp ?? false) {
      selectedNotificationPayload =
          notificationAppLaunchDetails!.notificationResponse?.payload;

    }

    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('appicon');

    final List<DarwinNotificationCategory> darwinNotificationCategories =
    <DarwinNotificationCategory>[
      DarwinNotificationCategory(
        darwinNotificationCategoryText,
        actions: <DarwinNotificationAction>[
          DarwinNotificationAction.text(
            'text_1',
            'Action 1',
            buttonTitle: 'Send',
            placeholder: 'Placeholder',
          ),
        ],
      ),
      DarwinNotificationCategory(
        darwinNotificationCategoryPlain,
        actions: <DarwinNotificationAction>[
          DarwinNotificationAction.plain(
            'id_1',
            'Action 1', // <-- FIX: POSITIONAL ARGUMENT 'text' (Title)
          ),
          DarwinNotificationAction.plain(
            'id_2',
            'Action 2 (destructive)', // <-- FIX: POSITIONAL ARGUMENT 'text'
            options: <DarwinNotificationActionOption>{
              DarwinNotificationActionOption.destructive,
            },
          ),
          DarwinNotificationAction.plain(
            navigationActionId,
            'Action 3 (foreground)', // <-- FIX: POSITIONAL ARGUMENT 'text'
            options: <DarwinNotificationActionOption>{
              DarwinNotificationActionOption.foreground,
            },
          ),
          DarwinNotificationAction.plain(
            'id_4',
            'Action 4 (auth required)', // <-- FIX: POSITIONAL ARGUMENT 'text'
            options: <DarwinNotificationActionOption>{
              DarwinNotificationActionOption.authenticationRequired,
            },
          ),
        ],
        options: <DarwinNotificationCategoryOption>{
          DarwinNotificationCategoryOption.hiddenPreviewShowTitle,
        },
      )
    ];

    /// Note: permissions aren't requested here just to demonstrate that can be
    /// done later
    final DarwinInitializationSettings initializationSettingsDarwin =
    DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
      // The onDidReceiveLocalNotification parameter has been removed
      // from this constructor. Foreground notifications are now
      // handled by the onDidReceiveNotificationResponse in the
      // main initialize() call, which you already have.
      notificationCategories: darwinNotificationCategories,
    );
    final LinuxInitializationSettings initializationSettingsLinux =
    LinuxInitializationSettings(
      defaultActionName: 'Open notification',
      defaultIcon: AssetsLinuxIcon('icons/app_icon.png'),
    );
    final InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
      macOS: initializationSettingsDarwin,
      linux: initializationSettingsLinux,
    );
    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse:
          (NotificationResponse notificationResponse) {
        switch (notificationResponse.notificationResponseType) {
          case NotificationResponseType.selectedNotification:
            selectNotificationStream.add(notificationResponse.payload);
            break;
          case NotificationResponseType.selectedNotificationAction:
            if (notificationResponse.actionId == navigationActionId) {
              selectNotificationStream.add(notificationResponse.payload);
            }
            break;
        }
      },
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );
  }
}