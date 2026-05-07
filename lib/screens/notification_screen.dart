import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:whizz_ev/controllers/firestore_methods.dart';
import 'package:timeago/timeago.dart' as tego;
class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final NotificationController notificationController =
  Get.put(NotificationController());
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    notificationController.fetchNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: AppBar(
          elevation: 0,
          leading: GestureDetector(
              onTap: () {
                Get.back();
              },
              child: Icon(
                Icons.arrow_back_ios,
                color: Colors.black,
              )),
          title: Text('Notifications'.tr,style: TextStyle(
            color: Colors.black
          ),)),
      body: Obx(
            () => ListView.builder(
          itemCount: notificationController.notifications.length,
          itemBuilder: (context, index) {
            final notification = notificationController.notifications[index];
            final notificationTimestamp = notification['scheduledTime'] as String;
            // final dateTime = scheduledTime.toDate();
            final formattedDate = DateFormat('yyyy-MM-dd').format(DateTime.parse(notificationTimestamp));
            final formattedTime = DateFormat('HH:mm').format(DateTime.parse(notificationTimestamp));

            return Column(
              children: [
                if (index == 0 ||
                    formattedDate !=
                        DateFormat('yyyy-MM-dd').format(
                            DateTime.parse(notificationController
                                .notifications[index - 1]['scheduledTime'] as String)))
                  Text(
                    formattedDate,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ListTile(
                  title: Text(notification['title']),
                  subtitle: Text(notification['body']),
                  trailing: Text(
            tego.format(notification['timestamp'].toDate(),locale: 'en'),
                    style: TextStyle(fontSize: 12),
                ),
                )
              ],
            );
          },
        ),
      ),
    );
  }
}
