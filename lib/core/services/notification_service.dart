//notification_service.dart

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  /// Initialize notifications
  static Future<void> init() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings();

    const InitializationSettings initializationSettings =
        InitializationSettings(android: androidSettings, iOS: iosSettings);

    // v21 requires named parameter 'settings'
    await notificationsPlugin.initialize(settings: initializationSettings);
  }

  /// Show a notification
  static Future<void> showNotification({
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'lecture_channel',
          'Lecture Alerts',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
        );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    // v21 requires named parameter 'id' (unique per notification)
    final int notificationId = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    await notificationsPlugin.show(
      id: notificationId, // ✅ required
      title: title, // ✅ required
      body: body, // ✅ required
      notificationDetails: notificationDetails, // ✅ required
    );
  }
}
