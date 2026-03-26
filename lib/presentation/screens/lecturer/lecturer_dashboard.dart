// import 'package:attendance_app/presentation/screens/lecturer/generate_qr_screen.dart';
// import 'package:attendance_app/presentation/screens/lecturer/sessiondetails.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';

// class LecturerDashboard extends StatefulWidget {
//   const LecturerDashboard({super.key});

//   @override
//   State<LecturerDashboard> createState() => _LecturerDashboardState();
// }

// class _LecturerDashboardState extends State<LecturerDashboard> {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//   final String lecturerId = FirebaseAuth.instance.currentUser!.uid;

//   String getGreeting() {
//     final hour = DateTime.now().hour;
//     if (hour < 12) return "Good Morning";
//     if (hour < 17) return "Good Afternoon";
//     return "Good Evening";
//   }

//   @override
//   Widget build(BuildContext context) {
//     final userEmail = FirebaseAuth.instance.currentUser?.email ?? "";

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Lecturer Dashboard"),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.logout),
//             onPressed: () async {
//               await FirebaseAuth.instance.signOut();
//               Navigator.popUntil(context, (route) => route.isFirst);
//             },
//           ),
//         ],
//       ),

//       floatingActionButton: FloatingActionButton.extended(
//         label: const Text("Start Lecture"),
//         icon: const Icon(Icons.qr_code),
//         onPressed: () {
//           Navigator.push(
//             context,
//             MaterialPageRoute(builder: (_) => const GenerateQRScreen()),
//           );
//         },
//       ),

//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             /// Greeting
//             Text(
//               "${getGreeting()},",
//               style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
//             ),
//             Text(
//               userEmail,
//               style: const TextStyle(color: Colors.grey, fontSize: 16),
//             ),
//             const SizedBox(height: 20),

//             /// STATS
//             StreamBuilder<QuerySnapshot>(
//               stream: _firestore
//                   .collection("sessions")
//                   .where("lecturerId", isEqualTo: lecturerId)
//                   .snapshots(),
//               builder: (context, snapshot) {
//                 if (!snapshot.hasData) {
//                   return const Center(child: CircularProgressIndicator());
//                 }

//                 final sessions = snapshot.data!.docs;

//                 int activeSessions = 0;
//                 int totalAttendance = 0;

//                 return FutureBuilder(
//                   future: Future.wait(
//                     sessions.map((session) async {
//                       if (session['active'] == true) activeSessions++;

//                       final attendanceSnapshot = await _firestore
//                           .collection("attendance")
//                           .where("sessionId", isEqualTo: session.id)
//                           .get();

//                       totalAttendance += attendanceSnapshot.docs.length;
//                     }),
//                   ),
//                   builder: (context, statSnap) {
//                     if (statSnap.connectionState != ConnectionState.done) {
//                       return const Center(child: CircularProgressIndicator());
//                     }

//                     return Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         _buildStatCard(
//                           "Sessions",
//                           sessions.length.toString(),
//                           Icons.schedule,
//                         ),
//                         _buildStatCard(
//                           "Active",
//                           activeSessions.toString(),
//                           Icons.play_circle,
//                         ),
//                         _buildStatCard(
//                           "Attendance",
//                           totalAttendance.toString(),
//                           Icons.people,
//                         ),
//                       ],
//                     );
//                   },
//                 );
//               },
//             ),

//             const SizedBox(height: 20),

//             /// TITLE
//             const Text(
//               "Your Lecture Sessions",
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),

//             const SizedBox(height: 10),

//             /// SESSION LIST
//             Expanded(
//               child: StreamBuilder<QuerySnapshot>(
//                 stream: _firestore
//                     .collection("sessions")
//                     .where("lecturerId", isEqualTo: lecturerId)
//                     .orderBy("startTime", descending: true)
//                     .snapshots(),
//                 builder: (context, snapshot) {
//                   /// HANDLE INDEX ERROR
//                   if (snapshot.hasError) {
//                     final error = snapshot.error.toString();

//                     if (error.contains("failed-precondition")) {
//                       return _buildErrorState(
//                         icon: Icons.build,
//                         title: "Preparing your data...",
//                         message:
//                             "Setting things up. Please wait a moment or restart the app.",
//                       );
//                     }

//                     return _buildErrorState(
//                       icon: Icons.error,
//                       title: "Error",
//                       message: error,
//                     );
//                   }

//                   if (!snapshot.hasData) {
//                     return const Center(child: CircularProgressIndicator());
//                   }

//                   final sessions = snapshot.data!.docs;

//                   if (sessions.isEmpty) {
//                     return _buildErrorState(
//                       icon: Icons.class_,
//                       title: "No sessions yet",
//                       message: "Start your first lecture to begin.",
//                     );
//                   }

//                   return ListView.builder(
//                     itemCount: sessions.length,
//                     itemBuilder: (context, index) {
//                       final session = sessions[index];
//                       final startTime = (session['startTime'] as Timestamp)
//                           .toDate();

//                       final formattedTime =
//                           "${startTime.day}/${startTime.month}/${startTime.year} "
//                           "${startTime.hour}:${startTime.minute.toString().padLeft(2, '0')}";

//                       /// 🔥 Attendance Count per session
//                       return FutureBuilder<QuerySnapshot>(
//                         future: _firestore
//                             .collection("attendance")
//                             .where("sessionId", isEqualTo: session.id)
//                             .get(),
//                         builder: (context, attendanceSnap) {
//                           int attendanceCount = 0;

//                           if (attendanceSnap.hasData) {
//                             attendanceCount = attendanceSnap.data!.docs.length;
//                           }

//                           return Card(
//                             margin: const EdgeInsets.symmetric(vertical: 6),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                             elevation: 2,
//                             child: ListTile(
//                               contentPadding: const EdgeInsets.all(12),
//                               leading: const Icon(
//                                 Icons.class_,
//                                 size: 32,
//                                 color: Colors.blue,
//                               ),
//                               title: Text(
//                                 "Session ${session.id.substring(0, 6)}",
//                               ),
//                               subtitle: Text(
//                                 "Start: $formattedTime\n"
//                                 "Active: ${session['active'] ? 'Yes' : 'No'}\n"
//                                 "Attendance: $attendanceCount students",
//                               ),
//                               trailing: const Icon(Icons.arrow_forward_ios),
//                               onTap: () {
//                                 Navigator.push(
//                                   context,
//                                   MaterialPageRoute(
//                                     builder: (_) => SessionDetailsScreen(
//                                       sessionId: session.id,
//                                     ),
//                                   ),
//                                 );
//                               },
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

//   /// STAT CARD
//   Widget _buildStatCard(String title, String value, IconData icon) {
//     return Card(
//       color: Colors.blue.shade50,
//       elevation: 3,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Container(
//         width: 100,
//         height: 90,
//         padding: const EdgeInsets.all(10),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(icon, color: Colors.blue),
//             const SizedBox(height: 6),
//             Text(
//               value,
//               style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//             ),
//             Text(
//               title,
//               style: const TextStyle(fontSize: 12, color: Colors.grey),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   /// ERROR / EMPTY STATE UI
//   Widget _buildErrorState({
//     required IconData icon,
//     required String title,
//     required String message,
//   }) {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(icon, size: 60, color: Colors.grey),
//             const SizedBox(height: 15),
//             Text(
//               title,
//               style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 10),
//             Text(
//               message,
//               textAlign: TextAlign.center,
//               style: const TextStyle(color: Colors.grey),
//             ),
//             const SizedBox(height: 20),
//             ElevatedButton.icon(
//               onPressed: () {
//                 setState(() {});
//               },
//               icon: const Icon(Icons.refresh),
//               label: const Text("Retry"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:attendance_app/presentation/screens/lecturer/generate_qr_screen.dart';
import 'package:attendance_app/presentation/screens/lecturer/sessiondetails.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LecturerDashboard extends StatefulWidget {
  const LecturerDashboard({super.key});

  @override
  State<LecturerDashboard> createState() => _LecturerDashboardState();
}

class _LecturerDashboardState extends State<LecturerDashboard> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String lecturerId = FirebaseAuth.instance.currentUser!.uid;

  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Good Morning";
    if (hour < 17) return "Good Afternoon";
    return "Good Evening";
  }

  @override
  Widget build(BuildContext context) {
    final userEmail = FirebaseAuth.instance.currentUser?.email ?? "";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Lecturer Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.popUntil(context, (route) => route.isFirst);
            },
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        label: const Text("Start Lecture"),
        icon: const Icon(Icons.qr_code),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const GenerateQRScreen()),
          );
        },
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Greeting
            Text(
              "${getGreeting()},",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
            ),
            Text(
              userEmail,
              style: const TextStyle(color: Colors.grey, fontSize: 16),
            ),
            const SizedBox(height: 20),

            /// STATS
            StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection("sessions")
                  .where("lecturerId", isEqualTo: lecturerId)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final sessions = snapshot.data!.docs;

                int activeSessions = 0;
                int totalAttendance = 0;

                return FutureBuilder(
                  future: Future.wait(
                    sessions.map((session) async {
                      if (session['active'] == true) activeSessions++;

                      final attendanceSnapshot = await _firestore
                          .collection("attendance")
                          .where("sessionId", isEqualTo: session.id)
                          .get();

                      totalAttendance += attendanceSnapshot.docs.length;
                    }),
                  ),
                  builder: (context, statSnap) {
                    if (statSnap.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildStatCard(
                          "Sessions",
                          sessions.length.toString(),
                          Icons.schedule,
                        ),
                        _buildStatCard(
                          "Active",
                          activeSessions.toString(),
                          Icons.play_circle,
                        ),
                        _buildStatCard(
                          "Attendance",
                          totalAttendance.toString(),
                          Icons.people,
                        ),
                      ],
                    );
                  },
                );
              },
            ),

            const SizedBox(height: 20),

            /// TITLE
            const Text(
              "Your Lecture Sessions",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            /// SESSION LIST (NO INDEX NEEDED)
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection("sessions")
                    .where("lecturerId", isEqualTo: lecturerId)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return _buildErrorState(
                      icon: Icons.error,
                      title: "Error loading sessions",
                      message: snapshot.error.toString(),
                    );
                  }

                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final sessions = snapshot.data!.docs;

                  if (sessions.isEmpty) {
                    return _buildErrorState(
                      icon: Icons.class_,
                      title: "No sessions yet",
                      message: "Start your first lecture to begin.",
                    );
                  }

                  /// ✅ SORT LOCALLY (NO INDEX NEEDED)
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

                      final formattedTime =
                          "${startTime.day}/${startTime.month}/${startTime.year} "
                          "${startTime.hour}:${startTime.minute.toString().padLeft(2, '0')}";

                      /// Attendance count per session
                      return FutureBuilder<QuerySnapshot>(
                        future: _firestore
                            .collection("attendance")
                            .where("sessionId", isEqualTo: session.id)
                            .get(),
                        builder: (context, attendanceSnap) {
                          int attendanceCount = 0;

                          if (attendanceSnap.hasData) {
                            attendanceCount = attendanceSnap.data!.docs.length;
                          }

                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(12),
                              leading: const Icon(
                                Icons.class_,
                                size: 32,
                                color: Colors.blue,
                              ),
                              title: Text(
                                "Session ${session.id.substring(0, 6)}",
                              ),
                              subtitle: Text(
                                "Start: $formattedTime\n"
                                "Active: ${session['active'] ? 'Yes' : 'No'}\n"
                                "Attendance: $attendanceCount students",
                              ),
                              trailing: const Icon(Icons.arrow_forward_ios),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => SessionDetailsScreen(
                                      sessionId: session.id,
                                    ),
                                  ),
                                );
                              },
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

  /// STAT CARD
  Widget _buildStatCard(String title, String value, IconData icon) {
    return Card(
      color: Colors.blue.shade50,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: 100,
        height: 90,
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.blue),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  /// ERROR UI
  Widget _buildErrorState({
    required IconData icon,
    required String title,
    required String message,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 60, color: Colors.grey),
            const SizedBox(height: 15),
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
