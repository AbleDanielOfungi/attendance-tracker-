import 'package:awesome_notifications/awesome_notifications.dart';

class TimetableScheduler {
  /// =========================
  /// 🔔 MAIN SCHEDULER
  /// =========================
  static Future<void> scheduleTimetable({
    required int idBase,
    required String course,
    required String day,
    required String startTime,
  }) async {
    final parts = startTime.split(":");
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);

    final nextClassTime = _getNextOccurrence(day, hour, minute);

    /// 🔔 10 MIN BEFORE
    await _scheduleNotification(
      id: idBase,
      title: "📚 $course Lecture",
      body: "Starts in 10 minutes",
      time: nextClassTime.subtract(const Duration(minutes: 10)),
    );

    /// 🔔 5 MIN BEFORE
    await _scheduleNotification(
      id: idBase + 1,
      title: "📚 $course Lecture",
      body: "Starts in 5 minutes",
      time: nextClassTime.subtract(const Duration(minutes: 5)),
    );
  }

  /// =========================
  /// 🔥 NOTIFICATION SCHEDULER
  /// =========================
  static Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime time,
  }) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: id,
        channelKey: 'timetable_channel',
        title: title,
        body: body,
        notificationLayout: NotificationLayout.Default,
      ),

      schedule: NotificationCalendar(
        weekday: time.weekday,
        hour: time.hour,
        minute: time.minute,
        second: 0,
        millisecond: 0,
        repeats: true, // 🔥 weekly repeat
      ),
    );
  }

  /// =========================
  /// 📅 NEXT CLASS OCCURRENCE
  /// =========================
  static DateTime _getNextOccurrence(String day, int hour, int minute) {
    final now = DateTime.now();

    const daysMap = {
      "Monday": DateTime.monday,
      "Tuesday": DateTime.tuesday,
      "Wednesday": DateTime.wednesday,
      "Thursday": DateTime.thursday,
      "Friday": DateTime.friday,
      "Saturday": DateTime.saturday,
      "Sunday": DateTime.sunday,
    };

    final targetWeekday = daysMap[day]!;

    DateTime next = DateTime(
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    while (next.weekday != targetWeekday || next.isBefore(now)) {
      next = next.add(const Duration(days: 1));
    }

    return next;
  }
}