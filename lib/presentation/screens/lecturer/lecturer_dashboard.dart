// import 'package:attendance_app/presentation/screens/lecturer/generate_qr_screen.dart';
// import 'package:flutter/material.dart';

// class LecturerDashboard extends StatelessWidget {
//   const LecturerDashboard({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Lecturer Dashboard")),
//       body: Center(
//         child: ElevatedButton(
//           child: const Text("Start Lecture Session"),
//           onPressed: () {
//             Navigator.push(
//               context,
//               MaterialPageRoute(builder: (_) => const GenerateQRScreen()),
//             );
//           },
//         ),
//       ),
//     );
//   }
// }

//update two

// import 'package:attendance_app/presentation/screens/lecturer/generate_qr_screen.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';

// class LecturerDashboard extends StatelessWidget {
//   const LecturerDashboard({super.key});

//   @override
//   Widget build(BuildContext context) {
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
//             /// Welcome Section
//             const Text(
//               "Welcome Lecturer 👨‍🏫",
//               style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
//             ),

//             const SizedBox(height: 20),

//             /// Quick Action
//             SizedBox(
//               width: double.infinity,
//               height: 55,
//               child: ElevatedButton.icon(
//                 icon: const Icon(Icons.qr_code),
//                 label: const Text(
//                   "Start Lecture Session",
//                   style: TextStyle(fontSize: 16),
//                 ),
//                 onPressed: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(builder: (_) => const GenerateQRScreen()),
//                   );
//                 },
//               ),
//             ),

//             const SizedBox(height: 30),

//             /// Recent Sessions Title
//             const Text(
//               "Recent Lecture Sessions",
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),

//             const SizedBox(height: 10),

//             /// Sessions List
//             Expanded(
//               child: StreamBuilder<QuerySnapshot>(
//                 stream: FirebaseFirestore.instance
//                     .collection("sessions")
//                     .orderBy("startTime", descending: true)
//                     .snapshots(),
//                 builder: (context, snapshot) {
//                   if (!snapshot.hasData) {
//                     return const Center(child: CircularProgressIndicator());
//                   }

//                   final sessions = snapshot.data!.docs;

//                   if (sessions.isEmpty) {
//                     return const Center(child: Text("No lecture sessions yet"));
//                   }

//                   return ListView.builder(
//                     itemCount: sessions.length,
//                     itemBuilder: (context, index) {
//                       final session = sessions[index];

//                       final Timestamp startTime = session["startTime"];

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
//                             child: ListTile(
//                               leading: const Icon(
//                                 Icons.class_,
//                                 size: 32,
//                                 color: Colors.blue,
//                               ),

//                               title: Text(
//                                 "Session ID: ${session.id}",
//                                 style: const TextStyle(
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),

//                               subtitle: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text("Start Time: ${startTime.toDate()}"),

//                                   Text("Attendance: $attendanceCount students"),
//                                 ],
//                               ),

//                               trailing: const Icon(Icons.arrow_forward_ios),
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

import 'package:attendance_app/presentation/screens/lecturer/generate_qr_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class LecturerDashboard extends StatelessWidget {
  const LecturerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Lecturer Dashboard"),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Welcome Section
            const Text(
              "Welcome Lecturer 👨‍🏫",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            /// Quick Action
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.qr_code),
                label: const Text(
                  "Start Lecture Session",
                  style: TextStyle(fontSize: 16),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const GenerateQRScreen()),
                  );
                },
              ),
            ),

            const SizedBox(height: 30),

            /// Recent Sessions Title
            const Text(
              "Recent Lecture Sessions",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            /// Sessions List
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("sessions")
                    .orderBy("startTime", descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final sessions = snapshot.data!.docs;

                  if (sessions.isEmpty) {
                    return const Center(child: Text("No lecture sessions yet"));
                  }

                  return ListView.builder(
                    itemCount: sessions.length,
                    itemBuilder: (context, index) {
                      final session = sessions[index];

                      final Timestamp startTime = session["startTime"];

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
                            child: ListTile(
                              leading: const Icon(
                                Icons.class_,
                                size: 32,
                                color: Colors.blue,
                              ),

                              title: Text(
                                "Session ID: ${session.id}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("Start Time: ${startTime.toDate()}"),

                                  Text("Attendance: $attendanceCount students"),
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
