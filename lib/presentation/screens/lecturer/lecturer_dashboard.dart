// import 'package:attendance_app/presentation/screens/lecturer/generate_qr_screen.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';

// class LecturerDashboard extends StatelessWidget {
//   const LecturerDashboard({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final String lecturerId = FirebaseAuth.instance.currentUser!.uid;

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Lecturer Dashboard"),
//         centerTitle: true,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Welcome
//             const Text(
//               "Welcome Lecturer 👨‍🏫",
//               style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 20),

//             // Start new lecture
//             SizedBox(
//               width: double.infinity,
//               height: 55,
//               child: ElevatedButton.icon(
//                 icon: const Icon(Icons.qr_code),
//                 label: const Text("Start Lecture Session"),
//                 onPressed: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(builder: (_) => const GenerateQRScreen()),
//                   );
//                 },
//               ),
//             ),
//             const SizedBox(height: 30),

//             // Recent sessions
//             const Text(
//               "Your Lecture Sessions",
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 10),

//             Expanded(
//               child: StreamBuilder<QuerySnapshot>(
//                 stream: FirebaseFirestore.instance
//                     .collection("sessions")
//                     .where("lecturerId", isEqualTo: lecturerId)
//                     .snapshots(),
//                 builder: (context, snapshot) {
//                   if (snapshot.hasError) {
//                     return Center(child: Text("Error: ${snapshot.error}"));
//                   }
//                   if (!snapshot.hasData) {
//                     return const Center(child: CircularProgressIndicator());
//                   }

//                   final sessions = snapshot.data!.docs;

//                   if (sessions.isEmpty) {
//                     return const Center(child: Text("No sessions yet"));
//                   }

//                   // Sort sessions by startTime descending (latest first)
//                   sessions.sort((a, b) {
//                     final aTime = (a['startTime'] as Timestamp).toDate();
//                     final bTime = (b['startTime'] as Timestamp).toDate();
//                     return bTime.compareTo(aTime);
//                   });

//                   return ListView.builder(
//                     itemCount: sessions.length,
//                     itemBuilder: (context, index) {
//                       final session = sessions[index];
//                       final Timestamp startTimeStamp = session['startTime'];
//                       final startTime = startTimeStamp.toDate();

//                       return FutureBuilder<QuerySnapshot>(
//                         future: FirebaseFirestore.instance
//                             .collection("attendance")
//                             .where("sessionId", isEqualTo: session.id)
//                             .get(),
//                         builder: (context, attendanceSnapshot) {
//                           int attendanceCount = 0;
//                           if (attendanceSnapshot.hasData) {
//                             attendanceCount =
//                                 attendanceSnapshot.data!.docs.length;
//                           }

//                           return Card(
//                             margin: const EdgeInsets.symmetric(vertical: 8),
//                             elevation: 3,
//                             child: ListTile(
//                               leading: const Icon(
//                                 Icons.class_,
//                                 size: 32,
//                                 color: Colors.blue,
//                               ),
//                               title: Text(
//                                 "Session ${session.id.substring(0, 6)}",
//                                 style: const TextStyle(
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                               subtitle: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text("Start: $startTime"),
//                                   Text("Attendance: $attendanceCount students"),
//                                 ],
//                               ),
//                             ),
//                           );
//                         },
//                       );
//                     },
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:attendance_app/core/services/auth_service.dart';
import 'package:attendance_app/presentation/screens/lecturer/generate_qr_screen.dart';
import 'package:attendance_app/presentation/screens/login_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LecturerDashboard extends StatelessWidget {
  const LecturerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final String lecturerId = FirebaseAuth.instance.currentUser!.uid;
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Lecturer Dashboard"),
        centerTitle: true,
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
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Display logged-in admin email
            Text(
              "Welcome  ${user?.email ?? 'Unknown'}👨‍🏫",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // Start new lecture
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.qr_code),
                label: const Text("Start Lecture Session"),
                onPressed: () async {
                  // Navigate to GenerateQRScreen
                  final newSessionId = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const GenerateQRScreen()),
                  );

                  if (newSessionId != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Lecture session started!")),
                    );
                  }
                },
              ),
            ),
            const SizedBox(height: 30),

            const Text(
              "Your Lecture Sessions",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("sessions")
                    .where("lecturerId", isEqualTo: lecturerId)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(child: Text("Error: ${snapshot.error}"));
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final sessions = snapshot.data!.docs;

                  if (sessions.isEmpty) {
                    return const Center(child: Text("No sessions yet"));
                  }

                  // Sort sessions locally by startTime descending
                  sessions.sort((a, b) {
                    final aTime = (a['startTime'] as Timestamp).toDate();
                    final bTime = (b['startTime'] as Timestamp).toDate();
                    return bTime.compareTo(aTime);
                  });

                  return ListView.builder(
                    itemCount: sessions.length,
                    itemBuilder: (context, index) {
                      final session = sessions[index];
                      final startTime = (session['startTime'] as Timestamp)
                          .toDate();

                      return FutureBuilder<QuerySnapshot>(
                        future: FirebaseFirestore.instance
                            .collection("attendance")
                            .where("sessionId", isEqualTo: session.id)
                            .get(),
                        builder: (context, attendanceSnapshot) {
                          int attendanceCount = 0;
                          if (attendanceSnapshot.hasData) {
                            attendanceCount =
                                attendanceSnapshot.data!.docs.length;
                          }

                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            elevation: 3,
                            child: ListTile(
                              leading: const Icon(
                                Icons.class_,
                                size: 32,
                                color: Colors.blue,
                              ),
                              title: Text(
                                "Session ${session.id.substring(0, 6)}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("Start: $startTime"),
                                  Text("Attendance: $attendanceCount students"),
                                  Text(
                                    "Active: ${session['active'] ? "Yes" : "No"}",
                                    style: TextStyle(
                                      color: session['active']
                                          ? Colors.green
                                          : Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                              trailing: const Icon(Icons.arrow_forward_ios),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
