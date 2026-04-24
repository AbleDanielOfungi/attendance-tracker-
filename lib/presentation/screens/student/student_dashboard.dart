

// import 'package:attendance_app/presentation/screens/login_screen.dart';
// import 'package:attendance_app/presentation/screens/student/scan_qr_screen.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/material.dart';
// import 'package:fl_chart/fl_chart.dart';

// class StudentDashboard extends StatefulWidget {
//   const StudentDashboard({super.key});

//   @override
//   State<StudentDashboard> createState() => _StudentDashboardState();
// }

// class _StudentDashboardState extends State<StudentDashboard> {
//   String searchQuery = "";

//   String getGreeting() {
//     final hour = DateTime.now().hour;
//     if (hour < 12) return "Good Morning ☀️";
//     if (hour < 17) return "Good Afternoon 🌤️";
//     return "Good Evening 🌙";
//   }

//   @override
//   void initState() {
//     super.initState();
//     saveToken();
//   }

//   Future<void> saveToken() async {
//     final user = FirebaseAuth.instance.currentUser;
//     final token = await FirebaseMessaging.instance.getToken();

//     if (user != null && token != null) {
//       await FirebaseFirestore.instance
//           .collection("users")
//           .doc(user.uid)
//           .update({"fcmToken": token});
//     }
//   }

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
//     final user = FirebaseAuth.instance.currentUser!;

//     return Scaffold(
//       backgroundColor: Colors.grey.shade100,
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
//           /// HEADER
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.all(20),
//             decoration: const BoxDecoration(
//               gradient: LinearGradient(colors: [Colors.blue, Colors.indigo]),
//               borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(getGreeting(),
//                     style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 22,
//                         fontWeight: FontWeight.bold)),
//                 Text(user.email ?? "",
//                     style: const TextStyle(color: Colors.white70)),
//               ],
//             ),
//           ),

//           const SizedBox(height: 10),

//           /// ANALYTICS
//           FutureBuilder(
//             future: Future.wait([
//               firestore
//                   .collection("attendance")
//                   .where("studentId", isEqualTo: user.uid)
//                   .get(),
//               firestore.collection("sessions").get(),
//             ]),
//             builder: (context, snapshot) {
//               if (!snapshot.hasData) {
//                 return const CircularProgressIndicator();
//               }

//               final attendanceDocs =
//                   (snapshot.data![0] as QuerySnapshot).docs;
//               final sessionDocs = (snapshot.data![1] as QuerySnapshot).docs;

//               final attended = attendanceDocs.length;
//               final totalSessions = sessionDocs.length;
//               final missed = totalSessions - attended;

//               final percent = totalSessions == 0
//                   ? 0
//                   : ((attended / totalSessions) * 100).round();

//               return Column(
//                 children: [
//                   /// STAT CARDS
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 10),
//                     child: Row(
//                       children: [
//                         _card("Attended", "$attended", Colors.green),
//                         _card("Missed", "$missed", Colors.red),
//                         _card("Rate", "$percent%", Colors.blue),
//                       ],
//                     ),
//                   ),

//                   const SizedBox(height: 10),

//                   /// CHART
//                   SizedBox(
//                     height: 150,
//                     child: PieChart(
//                       PieChartData(sections: [
//                         PieChartSectionData(
//                           value: attended.toDouble(),
//                         ),
//                         PieChartSectionData(
//                           value: missed.toDouble(),
//                         ),
//                       ]),
//                     ),
//                   ),
//                 ],
//               );
//             },
//           ),

//           const SizedBox(height: 10),

//           /// ACTIVE SESSIONS
//           Expanded(
//             child: StreamBuilder(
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
//                   return const Center(child: Text("No live sessions"));
//                 }

//                 return ListView(
//                   children: sessions.map((session) {
//                     final data =
//                         session.data() as Map<String, dynamic>;

//                     return FutureBuilder(
//                       future: firestore
//                           .collection("attendance")
//                           .where("sessionId", isEqualTo: session.id)
//                           .where("studentId", isEqualTo: user.uid)
//                           .get(),
//                       builder: (context, snap) {
//                         final attended =
//                             snap.hasData && snap.data!.docs.isNotEmpty;

//                         return Card(
//                           child: ListTile(
//                             leading: const Icon(Icons.live_tv,
//                                 color: Colors.red),
//                             title: Text(data['course'] ?? "Session"),
//                             subtitle: const Text("Live Now"),
//                             trailing: attended
//                                 ? const Chip(
//                                     label: Text("Attended"),
//                                     backgroundColor: Colors.green,
//                                   )
//                                 : ElevatedButton(
//                                     child: const Text("Scan"),
//                                     onPressed: () {
//                                       Navigator.push(
//                                         context,
//                                         MaterialPageRoute(
//                                           builder: (_) =>
//                                               const ScanQRScreen(),
//                                         ),
//                                       );
//                                     },
//                                   ),
//                           ),
//                         );
//                       },
//                     );
//                   }).toList(),
//                 );
//               },
//             ),
//           ),

//           const Divider(),

//           /// HISTORY
//           Expanded(
//             child: StreamBuilder(
//               stream: firestore
//                   .collection("attendance")
//                   .where("studentId", isEqualTo: user.uid)
//                   .orderBy("time", descending: true)
//                   .snapshots(),
//               builder: (context, snapshot) {
//                 if (!snapshot.hasData) {
//                   return const CircularProgressIndicator();
//                 }

//                 final records = snapshot.data!.docs;

//                 return ListView.builder(
//                   itemCount: records.length,
//                   itemBuilder: (context, i) {
//                     final data =
//                         records[i].data() as Map<String, dynamic>;

//                     final time = data['time'] is Timestamp
//                         ? (data['time'] as Timestamp).toDate()
//                         : DateTime.now();

//                     return ListTile(
//                       leading: const Icon(Icons.check_circle,
//                           color: Colors.green),
//                       title: Text(
//                           "Session ${data['sessionId'].toString().substring(0, 6)}"),
//                       subtitle:
//                           Text("${time.day}/${time.month}/${time.year}"),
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

//   Widget _card(String title, String value, Color color) {
//     return Expanded(
//       child: Container(
//         margin: const EdgeInsets.all(5),
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           color: color.withOpacity(0.1),
//           borderRadius: BorderRadius.circular(15),
//         ),
//         child: Column(
//           children: [
//             Text(value,
//                 style: TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 18,
//                     color: color)),
//             Text(title),
//           ],
//         ),
//       ),
//     );
//   }
// }



// import 'package:attendance_app/presentation/screens/login_screen.dart';
// import 'package:attendance_app/presentation/screens/student/scan_qr_screen.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/material.dart';
// import 'package:fl_chart/fl_chart.dart';

// class StudentDashboard extends StatefulWidget {
//   const StudentDashboard({super.key});

//   @override
//   State<StudentDashboard> createState() => _StudentDashboardState();
// }

// class _StudentDashboardState extends State<StudentDashboard> {
//   String searchQuery = "";

//   String getGreeting() {
//     final hour = DateTime.now().hour;
//     if (hour < 12) return "Good Morning ☀️";
//     if (hour < 17) return "Good Afternoon 🌤️";
//     return "Good Evening 🌙";
//   }

//   @override
//   void initState() {
//     super.initState();
//     saveToken();
//   }

//   Future<void> saveToken() async {
//     final user = FirebaseAuth.instance.currentUser;
//     final token = await FirebaseMessaging.instance.getToken();

//     if (user != null && token != null) {
//       await FirebaseFirestore.instance
//           .collection("users")
//           .doc(user.uid)
//           .update({"fcmToken": token});
//     }
//   }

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
//     final user = FirebaseAuth.instance.currentUser!;

//     return Scaffold(
//       backgroundColor: Colors.grey.shade100,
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
//           /// HEADER
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.all(20),
//             decoration: const BoxDecoration(
//               gradient: LinearGradient(colors: [Colors.blue, Colors.indigo]),
//               borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(getGreeting(),
//                     style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 22,
//                         fontWeight: FontWeight.bold)),
//                 Text(user.email ?? "",
//                     style: const TextStyle(color: Colors.white70)),
//               ],
//             ),
//           ),

//           const SizedBox(height: 10),

//           /// ANALYTICS
//           FutureBuilder(
//             future: Future.wait([
//               firestore
//                   .collection("attendance")
//                   .where("studentId", isEqualTo: user.uid)
//                   .get(),
//               firestore.collection("sessions").get(),
//             ]),
//             builder: (context, snapshot) {
//               if (!snapshot.hasData) {
//                 return const CircularProgressIndicator();
//               }

//               final attendanceDocs =
//                   (snapshot.data![0] as QuerySnapshot).docs;
//               final sessionDocs = (snapshot.data![1] as QuerySnapshot).docs;

//               final attended = attendanceDocs.length;
//               final totalSessions = sessionDocs.length;
//               final missed = totalSessions - attended;

//               final percent = totalSessions == 0
//                   ? 0
//                   : ((attended / totalSessions) * 100).round();

//               return Column(
//                 children: [
//                   /// STAT CARDS
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 10),
//                     child: Row(
//                       children: [
//                         _card("Attended", "$attended", Colors.green),
//                         _card("Missed", "$missed", Colors.red),
//                         _card("Rate", "$percent%", Colors.blue),
//                       ],
//                     ),
//                   ),

//                   const SizedBox(height: 10),

//                   /// CHART
//                   SizedBox(
//                     height: 150,
//                     child: PieChart(
//                       PieChartData(sections: [
//                         PieChartSectionData(
//                           value: attended.toDouble(),
//                         ),
//                         PieChartSectionData(
//                           value: missed.toDouble(),
//                         ),
//                       ]),
//                     ),
//                   ),
//                 ],
//               );
//             },
//           ),

//           const SizedBox(height: 10),

//           /// ACTIVE SESSIONS
//           Expanded(
//             child: StreamBuilder(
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
//                   return const Center(child: Text("No live sessions"));
//                 }

//                 return ListView(
//                   children: sessions.map((session) {
//                     final data =
//                         session.data() as Map<String, dynamic>;

//                     return FutureBuilder(
//                       future: firestore
//                           .collection("attendance")
//                           .where("sessionId", isEqualTo: session.id)
//                           .where("studentId", isEqualTo: user.uid)
//                           .get(),
//                       builder: (context, snap) {
//                         final attended =
//                             snap.hasData && snap.data!.docs.isNotEmpty;

//                         return Card(
//                           child: ListTile(
//                             leading: const Icon(Icons.live_tv,
//                                 color: Colors.red),
//                             title: Text(data['course'] ?? "Session"),
//                             subtitle: const Text("Live Now"),
//                             trailing: attended
//                                 ? const Chip(
//                                     label: Text("Attended"),
//                                     backgroundColor: Colors.green,
//                                   )
//                                 : ElevatedButton(
//                                     child: const Text("Scan"),
//                                     onPressed: () {
//                                       Navigator.push(
//                                         context,
//                                         MaterialPageRoute(
//                                           builder: (_) =>
//                                               const ScanQRScreen(),
//                                         ),
//                                       );
//                                     },
//                                   ),
//                           ),
//                         );
//                       },
//                     );
//                   }).toList(),
//                 );
//               },
//             ),
//           ),

//           const Divider(),

//           /// HISTORY
//           Expanded(
//             child: StreamBuilder(
//               stream: firestore
//                   .collection("attendance")
//                   .where("studentId", isEqualTo: user.uid)
//                   .orderBy("time", descending: true)
//                   .snapshots(),
//               builder: (context, snapshot) {
//                 if (!snapshot.hasData) {
//                   return const CircularProgressIndicator();
//                 }

//                 final records = snapshot.data!.docs;

//                 return ListView.builder(
//                   itemCount: records.length,
//                   itemBuilder: (context, i) {
//                     final data =
//                         records[i].data() as Map<String, dynamic>;

//                     final time = data['time'] is Timestamp
//                         ? (data['time'] as Timestamp).toDate()
//                         : DateTime.now();

//                     return ListTile(
//                       leading: const Icon(Icons.check_circle,
//                           color: Colors.green),
//                       title: Text(
//                           "Session ${data['sessionId'].toString().substring(0, 6)}"),
//                       subtitle:
//                           Text("${time.day}/${time.month}/${time.year}"),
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

//   Widget _card(String title, String value, Color color) {
//     return Expanded(
//       child: Container(
//         margin: const EdgeInsets.all(5),
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           color: color.withOpacity(0.1),
//           borderRadius: BorderRadius.circular(15),
//         ),
//         child: Column(
//           children: [
//             Text(value,
//                 style: TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 18,
//                     color: color)),
//             Text(title),
//           ],
//         ),
//       ),
//     );
//   }
// }



import 'dart:async';
import 'package:attendance_app/presentation/screens/login_screen.dart';
import 'package:attendance_app/presentation/screens/student/scan_qr_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  final firestore = FirebaseFirestore.instance;
  final user = FirebaseAuth.instance.currentUser!;

  /// =========================
  /// 🌤 GREETING
  /// =========================
  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Good Morning ☀️";
    if (hour < 17) return "Good Afternoon 🌤️";
    return "Good Evening 🌙";
  }

  /// =========================
  /// 🔔 INIT
  /// =========================
  @override
  void initState() {
    super.initState();
    saveToken();
    checkUpcomingClasses();
  }

  Future<void> saveToken() async {
    final token = await FirebaseMessaging.instance.getToken();

    if (token != null) {
      await firestore.collection("users").doc(user.uid).update({
        "fcmToken": token,
      });
    }
  }

  /// =========================
  /// 🔔 SMART REMINDER HOOK
  /// =========================
  Future<void> checkUpcomingClasses() async {
    final now = DateTime.now();

    final timetables = await firestore.collection("timetables").get();

    for (var doc in timetables.docs) {
      final data = doc.data();

      final parts = data['startTime'].split(":");

      final classTime = DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(parts[0]),
        int.parse(parts[1]),
      );

      final diff = classTime.difference(now).inMinutes;

      if (diff == 10 || diff == 5) {
        debugPrint("🔔 Reminder: ${data['course']} in $diff minutes");
        // 👉 Hook Awesome Notifications here if needed
      }
    }
  }

  /// =========================
  /// 📤 EXPORT PDF
  /// =========================
  Future<void> exportPDF() async {
    final attendance = await firestore
        .collection("attendance")
        .where("studentId", isEqualTo: user.uid)
        .get();

    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Text(
            "Student Attendance Report",
            style: pw.TextStyle(
              fontSize: 22,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Text("Student: ${user.email}"),
          pw.Text("Generated: ${DateTime.now()}"),
          pw.Divider(),

          pw.Table.fromTextArray(
            headers: ["Course", "Date"],
            data: attendance.docs.map((doc) {
              final data = doc.data();
              final time = (data['time'] as Timestamp).toDate();

              return [
                data['course'] ?? "Unknown",
                "${time.day}/${time.month}/${time.year}"
              ];
            }).toList(),
          )
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  /// =========================
  /// 🚪 LOGOUT
  /// =========================
  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  /// =========================
  /// ⚠️ WARNING
  /// =========================
  Widget attendanceWarning(int attended, int totalSessions) {
    if (totalSessions == 0) return const SizedBox();

    final rate = (attended / totalSessions) * 100;

    if (rate >= 75) return const SizedBox();

    return Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning, color: Colors.red),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              "Low Attendance: ${rate.toStringAsFixed(1)}%",
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  /// =========================
  /// 📊 COURSE ANALYTICS
  /// =========================
  Widget courseAnalytics() {
    return StreamBuilder<QuerySnapshot>(
      stream: firestore
          .collection("attendance")
          .where("studentId", isEqualTo: user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();

        final records = snapshot.data!.docs;

        Map<String, int> courseStats = {};

        for (var doc in records) {
          final data = doc.data() as Map<String, dynamic>;
          final course = data['course'] ?? "Unknown";

          courseStats[course] = (courseStats[course] ?? 0) + 1;
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: courseStats.entries.map((e) {
            return ListTile(
              leading: const Icon(Icons.book),
              title: Text(e.key),
              trailing: Text("${e.value} sessions"),
            );
          }).toList(),
        );
      },
    );
  }

  /// =========================
  /// 📊 STATS
  /// =========================
  Widget statsSection() {
    return StreamBuilder<QuerySnapshot>(
      stream: firestore
          .collection("attendance")
          .where("studentId", isEqualTo: user.uid)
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
            final time = (data['time'] as Timestamp).toDate();

            if (now.difference(time).inDays <= 7) {
              thisWeek++;
            }

            if (lastSeen == "--") {
              lastSeen =
                  "${time.day}/${time.month} ${time.hour}:${time.minute}";
            }
          }
        }

        return Row(
          children: [
            _statCard("Total", total.toString(), Icons.check, Colors.green),
            _statCard("Week", thisWeek.toString(), Icons.calendar_today, Colors.blue),
            _statCard("Last", lastSeen, Icons.access_time, Colors.orange),
          ],
        );
      },
    );
  }

  /// =========================
  /// 🎨 UI CARD
  /// =========================
  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(5),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 5),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(title),
          ],
        ),
      ),
    );
  }

  /// =========================
  /// 📡 ACTIVE SESSIONS
  /// =========================
  Widget activeSessions() {
    return StreamBuilder<QuerySnapshot>(
      stream: firestore
          .collection("sessions")
          .where("active", isEqualTo: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();

        final sessions = snapshot.data!.docs;

        return Column(
          children: sessions.map((session) {
            final data = session.data() as Map<String, dynamic>;

            return Card(
              child: ListTile(
                leading: const Icon(Icons.live_tv, color: Colors.red),
                title: Text(data['course'] ?? "Session"),
                trailing: ElevatedButton(
                  child: const Text("Scan"),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ScanQRScreen(),
                      ),
                    );
                  },
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  /// =========================
  /// 🧱 BUILD
  /// =========================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      appBar: AppBar(
        title: const Text("Student Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: exportPDF,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: logout,
          ),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          children: [
            /// HEADER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue, Colors.indigo],
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(25),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(getGreeting(),
                      style: const TextStyle(
                          color: Colors.white, fontSize: 22)),
                  Text(user.email ?? "",
                      style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),

            const SizedBox(height: 10),

            statsSection(),

            /// WARNING
            attendanceWarning(10, 20), // replace with real values later

            const Divider(),

            /// COURSE ANALYTICS
            const Padding(
              padding: EdgeInsets.all(10),
              child: Text("Course Analytics",
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),

            courseAnalytics(),

            const Divider(),

            /// ACTIVE SESSIONS
            const Padding(
              padding: EdgeInsets.all(10),
              child: Text("Live Sessions",
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),

            activeSessions(),
          ],
        ),
      ),
    );
  }
}