import 'package:attendance_app/core/services/notification_service.dart';
import 'package:attendance_app/presentation/screens/student/scan_qr_screen.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Keeps track of lecture IDs already notified
  final Set<String> _notifiedLectures = {};

  /// Check and send lecture alerts 10 minutes before start
  void _checkLectureAlerts(List<QueryDocumentSnapshot> lectures) {
    final now = DateTime.now();

    for (var lecture in lectures) {
      final lectureId = lecture.id;

      // Skip if already notified
      if (_notifiedLectures.contains(lectureId)) continue;

      final startTime = (lecture['startTime'] as Timestamp).toDate();

      final difference = startTime.difference(now).inMinutes;

      // Trigger only if exactly 10 minutes before lecture
      if (difference <= 10 && difference >= 0) {
        NotificationService.showNotification(
          title: "Lecture Reminder",
          //title issue: if lecture title is too long, it may cause issues in notification display. Consider truncating or summarizing the title for better user experience.
          body: "${lecture['title']} starts in $difference minutes",
        );

        _notifiedLectures.add(lectureId);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Student Dashboard")),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection("lectures")
            .orderBy("startTime")
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final lectures = snapshot.data!.docs;

          // Check lecture alerts once per build
          _checkLectureAlerts(lectures);

          return ListView.builder(
            itemCount: lectures.length,
            itemBuilder: (context, index) {
              final lecture = lectures[index];
              final startTime = (lecture['startTime'] as Timestamp).toDate();

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  title: Text(lecture['title']),
                  subtitle: Text("Room: ${lecture['room']}\nStart: $startTime"),
                  trailing: ElevatedButton(
                    child: const Text("Scan QR"),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ScanQRScreen()),
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
