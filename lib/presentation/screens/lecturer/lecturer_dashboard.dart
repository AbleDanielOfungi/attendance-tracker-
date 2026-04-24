// import 'dart:async';
// import 'package:attendance_app/presentation/screens/lecturer/attendance_register.dart';
// import 'package:attendance_app/presentation/screens/lecturer/create_timetable.dart';
// import 'package:attendance_app/presentation/screens/lecturer/generate_qr_screen.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:fl_chart/fl_chart.dart';

// class LecturerDashboard extends StatefulWidget {
//   const LecturerDashboard({super.key});

//   @override
//   State<LecturerDashboard> createState() => _LecturerDashboardState();
// }

// class _LecturerDashboardState extends State<LecturerDashboard> {
//   final firestore = FirebaseFirestore.instance;
//   final lecturerId = FirebaseAuth.instance.currentUser!.uid;

//   Timer? timer;
//   Duration countdown = Duration.zero;

//   String searchQuery = "";
//   bool showOnlyActive = false;

//   // =========================
//   // 📊 REAL STATS
//   // =========================
//   Stream<Map<String, int>> statsStream() async* {
//     while (true) {
//       final sessions = await firestore
//           .collection("sessions")
//           .where("lecturerId", isEqualTo: lecturerId)
//           .get();

//       int active = sessions.docs.where((s) => s['active'] == true).length;

//       yield {
//         "sessions": sessions.docs.length,
//         "active": active,
//       };

//       await Future.delayed(const Duration(seconds: 5));
//     }
//   }

//   // =========================
//   // ⏱ COUNTDOWN
//   // =========================
//   void startCountdown(String startTime) {
//     timer?.cancel();

//     final parts = startTime.split(":");

//     timer = Timer.periodic(const Duration(seconds: 1), (_) {
//       final now = DateTime.now();

//       final target = DateTime(
//         now.year,
//         now.month,
//         now.day,
//         int.parse(parts[0]),
//         int.parse(parts[1]),
//       );

//       setState(() {
//         countdown = target.difference(now);
//       });
//     });
//   }

//   // =========================
//   // ▶️ START SESSION
//   // =========================
//   void startSession(Map<String, dynamic> data) async {
//     final doc = await firestore.collection("sessions").add({
//       "lecturerId": lecturerId,
//       "course": data['course'],
//       "room": data['room'],
//       "startTime": Timestamp.now(),
//       "active": true,
//       "timetableId": data['id'],
//     });

//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => GenerateQRScreen(
//           startTime: DateTime.now(),
//           course: data['course'],
//           room: data['room'],
//         ),
//       ),
//     );
//   }

//   // =========================
//   // ⛔ END SESSION
//   // =========================
//   Future<void> endSession(String sessionId) async {
//     await firestore.collection("sessions").doc(sessionId).update({
//       "active": false,
//       "endedAt": Timestamp.now(),
//     });

//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text("Session ended")),
//     );
//   }

//   // =========================
//   // 📊 GRAPH
//   // =========================
//   Widget attendanceChart(List<double> data) {
//     return SizedBox(
//       height: 200,
//       child: LineChart(
//         LineChartData(
//           titlesData: FlTitlesData(show: false),
//           borderData: FlBorderData(show: false),
//           lineBarsData: [
//             LineChartBarData(
//               isCurved: true,
//               spots: List.generate(
//                 data.length,
//                 (i) => FlSpot(i.toDouble(), data[i]),
//               ),
//             )
//           ],
//         ),
//       ),
//     );
//   }

//   // =========================
//   // 📅 TIMETABLE LIST
//   // =========================
//   Widget timetable() {
//     return StreamBuilder(
//       stream: firestore
//           .collection("timetables")
//           .where("lecturerId", isEqualTo: lecturerId)
//           .snapshots(),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) return const CircularProgressIndicator();

//         final docs = snapshot.data!.docs.where((doc) {
//           final data = doc.data();
//           final matchSearch = data['course']
//               .toString()
//               .toLowerCase()
//               .contains(searchQuery.toLowerCase());
//           return matchSearch;
//         }).toList();

//         return Column(
//           children: docs.map((doc) {
//             final data = doc.data();

//             return Card(
//               child: ListTile(
//                 title: Text(data['course']),
//                 subtitle: Text(
//                   "${data['day']} | ${data['startTime']} - ${data['endTime']}",
//                 ),
//                 trailing: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     ElevatedButton(
//                       child: const Text("Start"),
//                       onPressed: () {
//                         startCountdown(data['startTime']);
//                         startSession({...data, "id": doc.id});
//                       },
//                     ),
//                     const SizedBox(width: 8),
//                     IconButton(
//                       icon: const Icon(Icons.list),
//                       onPressed: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => AttendanceRegisterScreen(
//                               course: data['course'],
//                               sessionId: doc.id,
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           }).toList(),
//         );
//       },
//     );
//   }

//   // =========================
//   // 📡 ACTIVE SESSIONS
//   // =========================
//   Widget activeSessions() {
//     return StreamBuilder(
//       stream: firestore
//           .collection("sessions")
//           .where("lecturerId", isEqualTo: lecturerId)
//           .where("active", isEqualTo: true)
//           .snapshots(),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) return const SizedBox();

//         final docs = snapshot.data!.docs;

//         return Column(
//           children: docs.map((doc) {
//             final data = doc.data();

//             return Card(
//               color: Colors.green.shade50,
//               child: ListTile(
//                 title: Text(data['course']),
//                 subtitle: const Text("Active Session"),
//                 trailing: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     IconButton(
//                       icon: const Icon(Icons.stop, color: Colors.red),
//                       onPressed: () => endSession(doc.id),
//                     ),
//                     IconButton(
//                       icon: const Icon(Icons.analytics),
//                       onPressed: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => AttendanceRegisterScreen(
//                               course: data['course'],
//                               sessionId: doc.id,
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           }).toList(),
//         );
//       },
//     );
//   }

//   // =========================
//   // ⏱ COUNTDOWN CARD
//   // =========================
//   Widget countdownCard() {
//     if (countdown == Duration.zero) return const SizedBox();

//     return Card(
//       color: Colors.orange.shade100,
//       child: Padding(
//         padding: const EdgeInsets.all(12),
//         child: Text(
//           "Next class in: ${countdown.inMinutes}:${(countdown.inSeconds % 60).toString().padLeft(2, '0')}",
//         ),
//       ),
//     );
//   }

//   // =========================
//   // 📦 BUILD
//   // =========================
//   @override
//   Widget build(BuildContext context) {
//     final email = FirebaseAuth.instance.currentUser?.email ?? "";

//     return Scaffold(
//       floatingActionButton: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           FloatingActionButton.extended(
//             heroTag: "tt",
//             icon: const Icon(Icons.calendar_month),
//             label: const Text("Timetable"),
//             onPressed: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) => const CreateTimetableScreen(),
//                 ),
//               );
//             },
//           ),
//         ],
//       ),

//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             // HEADER
//             Container(
//               padding: const EdgeInsets.all(20),
//               decoration: const BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [Colors.indigo, Colors.blue],
//                 ),
//                 borderRadius: BorderRadius.all(Radius.circular(20)),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     "Lecturer Dashboard",
//                     style: TextStyle(color: Colors.white, fontSize: 20),
//                   ),
//                   Text(email,
//                       style: const TextStyle(color: Colors.white70)),
//                 ],
//               ),
//             ),

//             const SizedBox(height: 20),

//             countdownCard(),

//             const SizedBox(height: 20),

//             // SEARCH + FILTER
//             TextField(
//               decoration: const InputDecoration(
//                 hintText: "Search course...",
//                 prefixIcon: Icon(Icons.search),
//               ),
//               onChanged: (v) => setState(() => searchQuery = v),
//             ),

//             SwitchListTile(
//               title: const Text("Show Active Sessions Only"),
//               value: showOnlyActive,
//               onChanged: (v) => setState(() => showOnlyActive = v),
//             ),

//             const SizedBox(height: 20),

//             // STATS
//             StreamBuilder<Map<String, int>>(
//               stream: statsStream(),
//               builder: (context, snapshot) {
//                 final sessions = snapshot.data?["sessions"] ?? 0;
//                 final active = snapshot.data?["active"] ?? 0;

//                 return Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                   children: [
//                     _card("Sessions", sessions.toString(), Icons.class_),
//                     _card("Active", active.toString(), Icons.play_arrow),

//                   ],
//                 );
//               },
//             ),

//             const SizedBox(height: 20),

//             if (showOnlyActive) activeSessions() else timetable(),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _card(String title, String value, IconData icon) {
//     return Card(
//       child: Container(
//         width: 120,
//         padding: const EdgeInsets.all(12),
//         child: Column(
//           children: [
//             Icon(icon),
//             Text(value,
//                 style: const TextStyle(fontWeight: FontWeight.bold)),
//             Text(title),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'dart:async';
import 'package:attendance_app/core/services/report_service.dart';
import 'package:attendance_app/presentation/screens/lecturer/attendance_register.dart';
import 'package:attendance_app/presentation/screens/lecturer/create_timetable.dart';
import 'package:attendance_app/presentation/screens/lecturer/generate_qr_screen.dart';
import 'package:attendance_app/presentation/screens/login_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class LecturerDashboard extends StatefulWidget {
  const LecturerDashboard({super.key});

  @override
  State<LecturerDashboard> createState() => _LecturerDashboardState();
}

class _LecturerDashboardState extends State<LecturerDashboard> {
  final firestore = FirebaseFirestore.instance;
  final lecturerId = FirebaseAuth.instance.currentUser!.uid;

  Timer? timer;
  Duration countdown = Duration.zero;

  String searchQuery = "";
  bool showOnlyActive = false;

  // Future<void> _logout(BuildContext context) async {
  //   final confirm = await showDialog<bool>(
  //     context: context,
  //     builder: (context) {
  //       return AlertDialog(
  //         title: const Text("Logout"),
  //         content: const Text("Are you sure you want to logout?"),
  //         actions: [
  //           TextButton(
  //             child: const Text("Cancel"),
  //             onPressed: () => Navigator.pop(context, false),
  //           ),
  //           ElevatedButton(
  //             child: const Text("Logout"),
  //             onPressed: () => Navigator.pop(context, true),
  //           ),
  //         ],
  //       );
  //     },
  //   );

  //   if (confirm != true) return;

  //   try {
  //     // 🔥 STOP TIMER
  //     timer?.cancel();

  //     // 🔥 OPTIONAL: add a mounted check trigger
  //     if (!mounted) return;

  //     // 🔥 SIGN OUT
  //     await FirebaseAuth.instance.signOut();

  //     // 🔥 NAVIGATE
  //     Navigator.pushAndRemoveUntil(
  //       context,
  //       MaterialPageRoute(builder: (_) => const LoginScreen()),
  //       (route) => false,
  //     );
  //   } catch (e) {
  //     ScaffoldMessenger.of(
  //       context,
  //     ).showSnackBar(SnackBar(content: Text("Logout failed: $e")));
  //   }
  // }
  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  // =========================
  // 📊 REAL STATS + ATTENDANCE %
  // =========================
  Stream<Map<String, dynamic>> statsStream() async* {
    while (true) {
      final sessions = await firestore
          .collection("sessions")
          .where("lecturerId", isEqualTo: lecturerId)
          .get();

      int active = sessions.docs.where((s) => s['active'] == true).length;

      int totalAttendance = 0;

      for (var s in sessions.docs) {
        final attendance = await firestore
            .collection("attendance")
            .where("sessionId", isEqualTo: s.id)
            .get();

        totalAttendance += attendance.docs.length;
      }

      yield {
        "sessions": sessions.docs.length,
        "active": active,
        "attendance": totalAttendance,
      };

      await Future.delayed(const Duration(seconds: 5));
    }
  }

  // =========================
  // ⏱ COUNTDOWN
  // =========================
  void startCountdown(String startTime) {
    timer?.cancel();

    final parts = startTime.split(":");

    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final now = DateTime.now();

      final target = DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(parts[0]),
        int.parse(parts[1]),
      );

      setState(() {
        countdown = target.difference(now);
      });
    });
  }

  // =========================
  // ▶️ START SESSION
  // =========================
  void startSession(Map<String, dynamic> data) async {
    final doc = await firestore.collection("sessions").add({
      "lecturerId": lecturerId,
      "course": data['course'],
      "room": data['room'],
      "startTime": Timestamp.now(),
      "active": true,
      "timetableId": data['id'],
    });

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GenerateQRScreen(
          startTime: DateTime.now(),
          course: data['course'],
          room: data['room'],
        ),
      ),
    );
  }

  // =========================
  // ⛔ END SESSION
  // =========================
  Future<void> endSession(String sessionId) async {
    await firestore.collection("sessions").doc(sessionId).update({
      "active": false,
      "endedAt": Timestamp.now(),
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Session ended successfully")));
  }

  // =========================
  // 📊 ATTENDANCE GRAPH
  // =========================
  Future<List<double>> fetchAttendanceTrend() async {
    final sessions = await firestore
        .collection("sessions")
        .where("lecturerId", isEqualTo: lecturerId)
        .get();

    List<double> trend = [];

    for (var s in sessions.docs) {
      final attendance = await firestore
          .collection("attendance")
          .where("sessionId", isEqualTo: s.id)
          .get();

      trend.add(attendance.docs.length.toDouble());
    }

    return trend;
  }

  Widget attendanceChart(List<double> data) {
    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(show: false),
          lineBarsData: [
            LineChartBarData(
              isCurved: true,
              spots: List.generate(
                data.length,
                (i) => FlSpot(i.toDouble(), data[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================
  // 📅 TIMETABLE LIST
  // =========================
  Widget timetable() {
    return StreamBuilder(
      stream: firestore
          .collection("timetables")
          .where("lecturerId", isEqualTo: lecturerId)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const CircularProgressIndicator();

        final docs = snapshot.data!.docs.where((doc) {
          final data = doc.data();

          final matchSearch = data['course'].toString().toLowerCase().contains(
            searchQuery.toLowerCase(),
          );

          return matchSearch;
        }).toList();

        if (docs.isEmpty) {
          return const Text("No timetable found");
        }

        return Column(
          children: docs.map((doc) {
            final data = doc.data();

            return Card(
              child: ListTile(
                title: Text(data['course']),
                subtitle: Text(
                  "${data['day']} | ${data['startTime']} - ${data['endTime']}",
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ElevatedButton(
                      child: const Text("Start"),
                      onPressed: () {
                        startCountdown(data['startTime']);
                        startSession({...data, "id": doc.id});
                      },
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.analytics),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AttendanceRegisterScreen(
                              course: data['course'],
                              sessionId: doc.id,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  // =========================
  // 📡 ACTIVE SESSIONS
  // =========================
  Widget activeSessions() {
    return StreamBuilder(
      stream: firestore
          .collection("sessions")
          .where("lecturerId", isEqualTo: lecturerId)
          .where("active", isEqualTo: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();

        final docs = snapshot.data!.docs;

        if (docs.isEmpty) {
          return const Text("No active sessions");
        }

        return Column(
          children: docs.map((doc) {
            final data = doc.data();

            return Card(
              color: Colors.green.shade50,
              child: ListTile(
                title: Text(data['course']),
                subtitle: const Text("Active Session"),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.stop, color: Colors.red),
                      onPressed: () => endSession(doc.id),
                    ),
                    IconButton(
                      icon: const Icon(Icons.analytics),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AttendanceRegisterScreen(
                              course: data['course'],
                              sessionId: doc.id,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  // =========================
  // ⏱ COUNTDOWN CARD
  // =========================
  Widget countdownCard() {
    if (countdown == Duration.zero) return const SizedBox();

    return Card(
      color: Colors.orange.shade100,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
          "Next class in: ${countdown.inMinutes}:${(countdown.inSeconds % 60).toString().padLeft(2, '0')}",
        ),
      ),
    );
  }

  // =========================
  // 📦 BUILD
  // =========================
  @override
  Widget build(BuildContext context) {
    final email = FirebaseAuth.instance.currentUser?.email ?? "";

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.calendar_month),
        label: const Text("Timetable"),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateTimetableScreen()),
          );
        },
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SizedBox(height: 20),
            // HEADER
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.indigo, Colors.blue],
                    ),
                    borderRadius: BorderRadius.all(Radius.circular(20)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Lecturer Dashboard",
                        style: TextStyle(color: Colors.white, fontSize: 20),
                      ),
                      Text(
                        email,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),

                // Container(
                //   margin: const EdgeInsets.only(left: 20),
                //   padding: const EdgeInsets.all(20),
                //   decoration: BoxDecoration(
                //     color: Colors.blue.shade50,
                //     borderRadius: const BorderRadius.all(Radius.circular(20)),
                //   ),
                //   child: Column(
                //     children: [
                //       const Icon(Icons.person, size: 40, color: Colors.blue),
                //       Text(
                //         email.split("@").first,
                //         style: const TextStyle(fontWeight: FontWeight.bold),
                //       ),
                //     ],
                //   ),
                // ),
                IconButton(icon: const Icon(Icons.logout), onPressed: logout),
              ],
            ),

            const SizedBox(height: 20),

            countdownCard(),

            const SizedBox(height: 20),

            // SEARCH
            TextField(
              decoration: const InputDecoration(
                hintText: "Search course...",
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => searchQuery = v),
            ),

            SwitchListTile(
              title: const Text("Show Active Sessions Only"),
              value: showOnlyActive,
              onChanged: (v) => setState(() => showOnlyActive = v),
            ),

            const SizedBox(height: 20),

            // STATS
            StreamBuilder<Map<String, dynamic>>(
              stream: statsStream(),
              builder: (context, snapshot) {
                final sessions = snapshot.data?["sessions"] ?? 0;
                final active = snapshot.data?["active"] ?? 0;
                final attendance = snapshot.data?["attendance"] ?? 0;

                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _card("Sessions", sessions.toString(), Icons.class_),
                    _card("Active", active.toString(), Icons.play_arrow),
                    _card("Attendance", attendance.toString(), Icons.people),
                  ],
                );
              },
            ),

            const SizedBox(height: 20),

            // GRAPH
            FutureBuilder<List<double>>(
              future: fetchAttendanceTrend(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const SizedBox();
                return attendanceChart(snapshot.data!);
              },
            ),

            const SizedBox(height: 20),

            // CONTENT
            if (showOnlyActive) activeSessions() else timetable(),
          ],
        ),
      ),
    );
  }

  Widget _card(String title, String value, IconData icon) {
    return Card(
      child: Container(
        width: 110,
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(title),
          ],
        ),
      ),
    );
  }
}
