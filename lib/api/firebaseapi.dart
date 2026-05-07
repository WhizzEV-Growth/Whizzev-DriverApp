import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:whizz_ev/controllers/firestore_methods.dart';
import 'package:whizz_ev/firebase_options.dart';
import 'package:whizz_ev/services/notification.dart';

@pragma('vm:entry-point')
Future<void> handleBackgroundMessage(RemoteMessage message) async
{
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await Future.delayed(Duration(seconds: 1));
  String p= '${message.notification?.title}';
  String q= '${message.notification?.body}';
  bool? imageurl=message.notification?.android?.imageUrl.isNull;
  print(imageurl);
  await NotificationService.configureLocalTimeZone();
  if(imageurl==true){
    await NotificationService.zonedScheduleNotification(p,q);
    await NotificationService.storeNotificationData(
        p,
        q,
        DateTime.now());
  }
  else{
    String r= '${message.notification?.android?.imageUrl}';
    await NotificationService.showBigPictureNotificationURL(p, q, r);
    await NotificationService.storeNotificationData(
        p,
        q,
        DateTime.now());
    print(r);
  }

}
class FirebaseApi{
  final NotificationController _addData=NotificationController();
  final FirebaseMessaging _firebaseMessaging=FirebaseMessaging.instance;

  Future<void> initNotification()async{
    await _firebaseMessaging.requestPermission(
      alert: true,
      announcement: true,
      badge: true,
      carPlay: true,
      criticalAlert: true,
      provisional: true,
      sound: true
    );
    final fCMToken= await _firebaseMessaging.getToken();
    print('Token $fCMToken');
    await _addData.storeToken(fCMToken.toString());
    await _firebaseMessaging.subscribeToTopic('all');
    // await FirebaseMessaging.instance.setAutoInitEnabled(true);
    try {
      FirebaseMessaging.onMessage.listen(handleBackgroundMessage);
      // FirebaseMessaging.onBackgroundMessage(handleBackgroundMessage);
    }
    catch(e){
      print(e.toString());
    }
    }
}