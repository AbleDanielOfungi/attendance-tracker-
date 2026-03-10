// import 'package:attendance_app/core/services/notification_service.dart';
// import 'package:attendance_app/presentation/screens/student/scan_qr_screen.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';

// class StudentDashboard extends StatefulWidget {
//   const StudentDashboard({super.key});

//   @override
//   State<StudentDashboard> createState() => _StudentDashboardState();
// }

// class _StudentDashboardState extends State<StudentDashboard> {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   /// Keeps track of lecture IDs already notified
//   final Set<String> _notifiedLectures = {};

//   /// Send notification if lecture starts in 10 minutes
//   void _checkLectureAlerts(List<QueryDocumentSnapshot> sessions) {
//     final now = DateTime.now();

//     for (var session in sessions) {
//       final sessionId = session.id;

//       if (_notifiedLectures.contains(sessionId)) continue;

//       final Timestamp? startTimestamp = session['startTime'];
//       if (startTimestamp == null) continue;

//       final startTime = startTimestamp.toDate();
//       final difference = startTime.difference(now).inMinutes;

//       // Only notify exactly 10 minutes before
//       if (difference <= 10 && difference >= 0) {
//         final lectureTitle = session['title'] ?? "Lecture";
//         NotificationService.showNotification(
//           title: "Lecture Reminder",
//           body: "$lectureTitle starts in $difference minutes",
//         );

//         _notifiedLectures.add(sessionId);
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Student Dashboard")),
//       body: StreamBuilder<QuerySnapshot>(
//         stream: _firestore
//             .collection("sessions")
//             .where("active", isEqualTo: true) // only active sessions
//             .orderBy("startTime")
//             .snapshots(),
//         builder: (context, snapshot) {
//           // Handle errors from Firestore
//           if (snapshot.hasError) {
//             return Center(child: Text("Error: ${snapshot.error}"));
//           }

//           // Still loading
//           if (!snapshot.hasData) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           final sessions = snapshot.data!.docs;

//           // No sessions available
//           if (sessions.isEmpty) {
//             return const Center(child: Text("No active lectures available"));
//           }

//           // Check and send notifications
//           _checkLectureAlerts(sessions);

//           return ListView.builder(
//             itemCount: sessions.length,
//             itemBuilder: (context, index) {
//               final session = sessions[index];

//               final String title = session['title'] ?? "Lecture";
//               final String room = session['room'] ?? "Unknown Room";
//               final Timestamp? startTimestamp = session['startTime'];
//               final startTime = startTimestamp?.toDate() ?? DateTime.now();

//               return Card(
//                 margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
//                 child: ListTile(
//                   title: Text(
//                     title,
//                     style: const TextStyle(fontWeight: FontWeight.bold),
//                   ),
//                   subtitle: Text("Room: $room\nStart: $startTime"),
//                   trailing: ElevatedButton(
//                     child: const Text("Scan QR"),
//                     onPressed: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (_) => const ScanQRScreen()),
//                       );
//                     },
//                   ),
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }

import 'package:attendance_app/core/services/auth_service.dart';
import 'package:attendance_app/core/services/notification_service.dart';
import 'package:attendance_app/presentation/screens/login_screen.dart';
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
      final lectureData = lecture.data() as Map<String, dynamic>;
      final lectureId = lecture.id;

      // Skip if already notified
      if (_notifiedLectures.contains(lectureId)) continue;

      final Timestamp? startTimestamp = lectureData['startTime'];
      if (startTimestamp == null) continue;

      final startTime = startTimestamp.toDate();
      final difference = startTime.difference(now).inMinutes;

      // Trigger only if 0 <= difference <= 10
      if (difference <= 10 && difference >= 0) {
        final title = lectureData.containsKey('title')
            ? lectureData['title']
            : "Lecture";

        NotificationService.showNotification(
          title: "Lecture Reminder",
          body: "$title starts in $difference minutes",
        );

        _notifiedLectures.add(lectureId);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Student Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Sign Out",
            onPressed: () async {
              await AuthService().logout();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection("lectures")
            .orderBy("startTime")
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No upcoming lectures"));
          }

          final lectures = snapshot.data!.docs;

          // Check lecture alerts once per build
          _checkLectureAlerts(lectures);

          return ListView.builder(
            itemCount: lectures.length,
            itemBuilder: (context, index) {
              final lecture = lectures[index];
              final lectureData = lecture.data() as Map<String, dynamic>;

              final Timestamp? startTimestamp = lectureData['startTime'];
              final startTime = startTimestamp?.toDate() ?? DateTime.now();
              final title = lectureData.containsKey('title')
                  ? lectureData['title']
                  : "Lecture";
              final room = lectureData.containsKey('room')
                  ? lectureData['room']
                  : "Unknown Room";

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: ListTile(
                  title: Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text("Room: $room\nStart: $startTime"),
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
