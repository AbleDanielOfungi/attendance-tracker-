import 'package:flutter/material.dart';
import 'package:awesome_notifications/awesome_notifications.dart';

class NotificationService {
  static Future<void> init() async {
    await AwesomeNotifications().initialize(
      null,
      [
        NotificationChannel(
          channelKey: 'timetable_channel',
          channelName: 'Timetable Alerts',
          channelDescription: 'Lecture reminders',
          importance: NotificationImportance.High,
          defaultColor: const Color(0xFF3F51B5), // ✅ FIXED
          ledColor: Colors.white,               // ✅ FIXED
          playSound: true,
        )
      ],
      debug: true,
    );

    await AwesomeNotifications().isNotificationAllowed().then((isAllowed) {
      if (!isAllowed) {
        AwesomeNotifications().requestPermissionToSendNotifications();
      }
    });
  }
}