// import 'package:attendance_app/presentation/screens/login_screen.dart';
// import 'package:attendance_app/presentation/screens/student/scan_qr_screen.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';

// class StudentDashboard extends StatelessWidget {
//   const StudentDashboard({super.key});

//   /// 🔥 Dynamic Greeting
//   String getGreeting() {
//     final hour = DateTime.now().hour;

//     if (hour < 12) return "Good Morning ☀️";
//     if (hour < 17) return "Good Afternoon 🌤️";
//     return "Good Evening 🌙";
//   }

//   /// 🔥 Logout
//   Future<void> logout(BuildContext context) async {
//     await FirebaseAuth.instance.signOut();

//     Navigator.pushAndRemoveUntil(
//       context,
//       MaterialPageRoute(builder: (_) => const LoginScreen()),
//       (route) => false,
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final firestore = FirebaseFirestore.instance;
//     final user = FirebaseAuth.instance.currentUser;

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Student Dashboard"),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.logout),
//             onPressed: () => logout(context),
//           ),
//         ],
//       ),

//       body: Column(
//         children: [
//           /// 🔥 HEADER (Greeting + Email)
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: Colors.blue.shade50,
//               borderRadius: const BorderRadius.vertical(
//                 bottom: Radius.circular(20),
//               ),
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   getGreeting(),
//                   style: const TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 const SizedBox(height: 5),
//                 Text(
//                   user?.email ?? "No Email",
//                   style: const TextStyle(color: Colors.grey),
//                 ),
//               ],
//             ),
//           ),

//           const SizedBox(height: 10),

//           /// 🔥 ACTIVE SESSIONS
//           Expanded(
//             flex: 2,
//             child: StreamBuilder<QuerySnapshot>(
//               stream: firestore
//                   .collection("sessions")
//                   .where("active", isEqualTo: true)
//                   .snapshots(),
//               builder: (context, snapshot) {
//                 if (!snapshot.hasData) {
//                   return const Center(child: CircularProgressIndicator());
//                 }

//                 final sessions = snapshot.data!.docs;

//                 if (sessions.isEmpty) {
//                   return const Center(
//                     child: Text("No active lectures right now"),
//                   );
//                 }

//                 return ListView.builder(
//                   itemCount: sessions.length,
//                   itemBuilder: (context, index) {
//                     final session = sessions[index];
//                     final data = session.data() as Map<String, dynamic>;

//                     /// ✅ SAFE startTime
//                     final startTime = data['startTime'] is Timestamp
//                         ? (data['startTime'] as Timestamp).toDate()
//                         : DateTime.now();

//                     return FutureBuilder<QuerySnapshot>(
//                       future: firestore
//                           .collection("attendance")
//                           .where("sessionId", isEqualTo: session.id)
//                           .where("studentId", isEqualTo: user!.uid)
//                           .get(),
//                       builder: (context, attendanceSnapshot) {
//                         final alreadyAttended =
//                             attendanceSnapshot.hasData &&
//                             attendanceSnapshot.data!.docs.isNotEmpty;

//                         return Card(
//                           margin: const EdgeInsets.symmetric(
//                             horizontal: 12,
//                             vertical: 8,
//                           ),
//                           elevation: 3,
//                           child: ListTile(
//                             leading: const Icon(
//                               Icons.circle,
//                               color: Colors.green,
//                             ),
//                             title: const Text(
//                               "LIVE Lecture",
//                               style: TextStyle(fontWeight: FontWeight.bold),
//                             ),
//                             subtitle: Text(
//                               "Started: ${startTime.hour}:${startTime.minute.toString().padLeft(2, '0')}",
//                             ),

//                             /// 🔥 STATUS / ACTION
//                             trailing: alreadyAttended
//                                 ? const Chip(
//                                     label: Text("Attended"),
//                                     backgroundColor: Colors.green,
//                                   )
//                                 : ElevatedButton(
//                                     child: const Text("Scan QR"),
//                                     onPressed: () {
//                                       Navigator.push(
//                                         context,
//                                         MaterialPageRoute(
//                                           builder: (_) => const ScanQRScreen(),
//                                         ),
//                                       );
//                                     },
//                                   ),
//                           ),
//                         );
//                       },
//                     );
//                   },
//                 );
//               },
//             ),
//           ),

//           const Divider(),

//           /// 🔥 ATTENDANCE HISTORY
//           Expanded(
//             flex: 3,
//             child: StreamBuilder<QuerySnapshot>(
//               stream: firestore
//                   .collection("attendance")
//                   .where("studentId", isEqualTo: user!.uid)
//                   .orderBy("time", descending: true)
//                   .snapshots(),
//               builder: (context, snapshot) {
//                 if (!snapshot.hasData) {
//                   return const Center(child: CircularProgressIndicator());
//                 }

//                 final records = snapshot.data!.docs;

//                 if (records.isEmpty) {
//                   return const Center(child: Text("No attendance history"));
//                 }

//                 return ListView.builder(
//                   itemCount: records.length,
//                   itemBuilder: (context, index) {
//                     final data = records[index].data() as Map<String, dynamic>;

//                     final time = data['time'] is Timestamp
//                         ? (data['time'] as Timestamp).toDate()
//                         : DateTime.now();

//                     return Card(
//                       margin: const EdgeInsets.symmetric(
//                         horizontal: 12,
//                         vertical: 6,
//                       ),
//                       child: ListTile(
//                         leading: const Icon(
//                           Icons.check_circle,
//                           color: Colors.blue,
//                         ),
//                         title: Text(
//                           "Session: ${data['sessionId'].toString().substring(0, 6)}",
//                         ),
//                         subtitle: Text(
//                           "${time.day}/${time.month}/${time.year} - ${time.hour}:${time.minute.toString().padLeft(2, '0')}",
//                         ),
//                       ),
//                     );
//                   },
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:attendance_app/presentation/screens/login_screen.dart';
import 'package:attendance_app/presentation/screens/student/scan_qr_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class StudentDashboard extends StatelessWidget {
  const StudentDashboard({super.key});

  /// Greeting
  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Good Morning ☀️";
    if (hour < 17) return "Good Afternoon 🌤️";
    return "Good Evening 🌙";
  }

  Future<void> logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final firestore = FirebaseFirestore.instance;
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      appBar: AppBar(
        title: const Text("Dashboard"),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => logout(context),
          ),
        ],
      ),

      body: Column(
        children: [
          /// 🔥 HEADER
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Colors.blue, Colors.indigo]),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  getGreeting(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  user?.email ?? "",
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          /// 🔥 STATS SECTION
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: StreamBuilder<QuerySnapshot>(
              stream: firestore
                  .collection("attendance")
                  .where("studentId", isEqualTo: user!.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                int total = 0;
                int thisWeek = 0;
                String lastSeen = "--";

                if (snapshot.hasData) {
                  final records = snapshot.data!.docs;
                  total = records.length;

                  final now = DateTime.now();

                  for (var doc in records) {
                    final data = doc.data() as Map<String, dynamic>;
                    if (data['time'] is Timestamp) {
                      final time = (data['time'] as Timestamp).toDate();

                      if (now.difference(time).inDays <= 7) {
                        thisWeek++;
                      }

                      if (lastSeen == "--") {
                        lastSeen =
                            "${time.day}/${time.month} ${time.hour}:${time.minute.toString().padLeft(2, '0')}";
                      }
                    }
                  }
                }

                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStatCard(
                      "Total",
                      total.toString(),
                      Icons.check_circle,
                      Colors.green,
                    ),
                    _buildStatCard(
                      "This Week",
                      thisWeek.toString(),
                      Icons.calendar_today,
                      Colors.blue,
                    ),
                    _buildStatCard(
                      "Last",
                      lastSeen,
                      Icons.access_time,
                      Colors.orange,
                    ),
                  ],
                );
              },
            ),
          ),

          const SizedBox(height: 10),

          /// 🔥 ACTIVE SESSIONS
          Expanded(
            flex: 2,
            child: StreamBuilder<QuerySnapshot>(
              stream: firestore
                  .collection("sessions")
                  .where("active", isEqualTo: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final sessions = snapshot.data!.docs;

                if (sessions.isEmpty) {
                  return const Center(child: Text("No live lectures"));
                }

                return ListView.builder(
                  itemCount: sessions.length,
                  itemBuilder: (context, index) {
                    final session = sessions[index];
                    final data = session.data() as Map<String, dynamic>;

                    final startTime = data['startTime'] is Timestamp
                        ? (data['startTime'] as Timestamp).toDate()
                        : DateTime.now();

                    return FutureBuilder<QuerySnapshot>(
                      future: firestore
                          .collection("attendance")
                          .where("sessionId", isEqualTo: session.id)
                          .where("studentId", isEqualTo: user.uid)
                          .get(),
                      builder: (context, attendanceSnapshot) {
                        final attended =
                            attendanceSnapshot.hasData &&
                            attendanceSnapshot.data!.docs.isNotEmpty;

                        return Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.shade300,
                                blurRadius: 5,
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.live_tv, color: Colors.red),

                              const SizedBox(width: 10),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "LIVE SESSION",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      "Started: ${startTime.hour}:${startTime.minute.toString().padLeft(2, '0')}",
                                    ),
                                  ],
                                ),
                              ),

                              attended
                                  ? const Chip(
                                      label: Text("Attended"),
                                      backgroundColor: Colors.green,
                                    )
                                  : ElevatedButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                const ScanQRScreen(),
                                          ),
                                        );
                                      },
                                      child: const Text("Scan"),
                                    ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),

          const Divider(),

          /// 🔥 HISTORY
          Expanded(
            flex: 3,
            child: StreamBuilder<QuerySnapshot>(
              stream: firestore
                  .collection("attendance")
                  .where("studentId", isEqualTo: user.uid)
                  .orderBy("time", descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final records = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: records.length,
                  itemBuilder: (context, index) {
                    final data = records[index].data() as Map<String, dynamic>;

                    final time = data['time'] is Timestamp
                        ? (data['time'] as Timestamp).toDate()
                        : DateTime.now();

                    return ListTile(
                      leading: const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                      ),
                      title: Text(
                        "Session ${data['sessionId'].toString().substring(0, 6)}",
                      ),
                      subtitle: Text("${time.day}/${time.month}/${time.year}"),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// 🔥 STAT CARD UI
  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 5),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 5),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(title, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
