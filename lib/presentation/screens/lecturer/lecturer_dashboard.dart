

// import 'dart:async';
// //import 'package:attendance_app/presentation/screens/lecturer/create_timetable_screen.dart';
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

//   // =========================
//   // 📊 REAL STATS STREAM
//   // =========================
//   Stream<Map<String, int>> statsStream() async* {
//     while (true) {
//       final sessions = await firestore
//           .collection("sessions")
//           .where("lecturerId", isEqualTo: lecturerId)
//           .get();

//       int active = 0;

//       for (var s in sessions.docs) {
//         if (s['active'] == true) active++;
//       }

//       yield {
//         "sessions": sessions.docs.length,
//         "active": active,
//       };

//       await Future.delayed(const Duration(seconds: 5));
//     }
//   }

//   // =========================
//   // ⏱ COUNTDOWN FROM TIMETABLE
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
//   // 🚀 START SESSION FROM TIMETABLE
//   // =========================
//   void startSessionFromTimetable(Map<String, dynamic> data) async {
//     final session = await firestore.collection("sessions").add({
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
//   // 📈 ATTENDANCE CHART
//   // =========================
//   Widget attendanceChart(List<double> data) {
//     return SizedBox(
//       height: 200,
//       child: LineChart(
//         LineChartData(
//           borderData: FlBorderData(show: false),
//           titlesData: FlTitlesData(show: false),
//           lineBarsData: [
//             LineChartBarData(
//               isCurved: true,
//               spots: List.generate(
//                 data.length,
//                 (i) => FlSpot(i.toDouble(), data[i]),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // =========================
//   // 📅 TIMETABLE WIDGET
//   // =========================
//   Widget timetable() {
//     return StreamBuilder(
//       stream: firestore
//           .collection("timetables")
//           .where("lecturerId", isEqualTo: lecturerId)
//           .snapshots(),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) return const CircularProgressIndicator();

//         final docs = snapshot.data!.docs;

//         return Column(
//           children: docs.map((doc) {
//             final data = doc.data();

//             return Card(
//               child: ListTile(
//                 title: Text(data['course']),
//                 subtitle: Text(
//                   "${data['day']} | ${data['startTime']} - ${data['endTime']}",
//                 ),
//                 // trailing: ElevatedButton(
//                 //   child: const Text("Start"),
//                 //   onPressed: () {
//                 //     startCountdown(data['startTime']);
//                 //     startSessionFromTimetable({
//                 //       ...data,
//                 //       "id": doc.id,
//                 //     });
//                 //   },
//                 // ),

//                 trailing: Row(
//   mainAxisSize: MainAxisSize.min,
//   children: [
//     ElevatedButton(
//       child: const Text("Start"),
//       onPressed: () {
//         startCountdown(data['startTime']);
//         startSessionFromTimetable({
//           ...data,
//           "id": doc.id,
//         });
//       },
//     ),

//     const SizedBox(width: 8),

//     IconButton(
//       icon: const Icon(Icons.list),
//       onPressed: () {
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (_) => AttendanceRegisterScreen(
//               course: data['course'],
//               sessionId: doc.id,
//             ),
//           ),
//         );
//       },
//     ),
//   ],
// ),
//               ),
//             );
//           }).toList(),
//         );
//       },
//     );
//   }

//   // =========================
//   // 📊 HEADER
//   // =========================
//   Widget header(String email) {
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: const BoxDecoration(
//         gradient: LinearGradient(colors: [Colors.indigo, Colors.blue]),
//         borderRadius: BorderRadius.all(Radius.circular(20)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             "Lecturer Dashboard",
//             style: TextStyle(color: Colors.white, fontSize: 20),
//           ),
//           Text(email, style: const TextStyle(color: Colors.white70)),
//         ],
//       ),
//     );
//   }

//   // =========================
//   // ⏱ COUNTDOWN UI
//   // =========================
//   Widget countdownCard() {
//     if (countdown == Duration.zero) return const SizedBox();

//     return Card(
//       color: Colors.orange.shade100,
//       child: Padding(
//         padding: const EdgeInsets.all(12),
//         child: Text(
//           "Next class starts in: ${countdown.inMinutes}:${(countdown.inSeconds % 60).toString().padLeft(2, '0')}",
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
//           const SizedBox(height: 10),
//           FloatingActionButton(
//             heroTag: "quick",
//             child: const Icon(Icons.qr_code),
//             onPressed: () {
//               startSessionFromTimetable({
//                 "course": "Quick Session",
//                 "room": "N/A",
//                 "startTime": "00:00",
//               });
//             },
//           ),
//         ],
//       ),

//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             header(email),
//             const SizedBox(height: 20),

//             countdownCard(),

//             const SizedBox(height: 20),

//             // =========================
//             // 📊 STATS CARDS
//             // =========================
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

//             const Align(
//               alignment: Alignment.centerLeft,
//               child: Text(
//                 "Timetable",
//                 style: TextStyle(fontWeight: FontWeight.bold),
//               ),
//             ),

//             timetable(),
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
//             Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
//             Text(title),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'dart:async';
import 'package:attendance_app/presentation/screens/lecturer/attendance_register.dart';
import 'package:attendance_app/presentation/screens/lecturer/create_timetable.dart';
import 'package:attendance_app/presentation/screens/lecturer/generate_qr_screen.dart';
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

  // =========================
  // 📊 REAL STATS
  // =========================
  Stream<Map<String, int>> statsStream() async* {
    while (true) {
      final sessions = await firestore
          .collection("sessions")
          .where("lecturerId", isEqualTo: lecturerId)
          .get();

      int active = sessions.docs.where((s) => s['active'] == true).length;

      yield {
        "sessions": sessions.docs.length,
        "active": active,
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

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Session ended")),
    );
  }

  // =========================
  // 📊 GRAPH
  // =========================
  Widget attendanceChart(List<double> data) {
    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          titlesData: FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              isCurved: true,
              spots: List.generate(
                data.length,
                (i) => FlSpot(i.toDouble(), data[i]),
              ),
            )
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
          final matchSearch = data['course']
              .toString()
              .toLowerCase()
              .contains(searchQuery.toLowerCase());
          return matchSearch;
        }).toList();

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
                      icon: const Icon(Icons.list),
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
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.extended(
            heroTag: "tt",
            icon: const Icon(Icons.calendar_month),
            label: const Text("Timetable"),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CreateTimetableScreen(),
                ),
              );
            },
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // HEADER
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
                  Text(email,
                      style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),

            const SizedBox(height: 20),

            countdownCard(),

            const SizedBox(height: 20),

            // SEARCH + FILTER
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
            StreamBuilder<Map<String, int>>(
              stream: statsStream(),
              builder: (context, snapshot) {
                final sessions = snapshot.data?["sessions"] ?? 0;
                final active = snapshot.data?["active"] ?? 0;

                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _card("Sessions", sessions.toString(), Icons.class_),
                    _card("Active", active.toString(), Icons.play_arrow),
                  ],
                );
              },
            ),

            const SizedBox(height: 20),

            if (showOnlyActive) activeSessions() else timetable(),
          ],
        ),
      ),
    );
  }

  Widget _card(String title, String value, IconData icon) {
    return Card(
      child: Container(
        width: 120,
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon),
            Text(value,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(title),
          ],
        ),
      ),
    );
  }
}