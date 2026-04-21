// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:pdf/widgets.dart' as pw;
// import 'package:printing/printing.dart';

// class AttendanceSessionScreen extends StatefulWidget {
//   final String sessionId;
//   final String course;

//   const AttendanceSessionScreen({
//     super.key,
//     required this.sessionId,
//     required this.course,
//   });

//   @override
//   State<AttendanceSessionScreen> createState() =>
//       _AttendanceSessionScreenState();
// }

// class _AttendanceSessionScreenState
//     extends State<AttendanceSessionScreen> {
//   final firestore = FirebaseFirestore.instance;

//   List<Map<String, dynamic>> students = [];
//   List<String> attendedIds = [];

//   String search = "";

//   @override
//   void initState() {
//     super.initState();
//     loadData();
//   }

//   /// =========================
//   /// 🔥 LOAD STUDENTS + ATTENDANCE
//   /// =========================
//   Future<void> loadData() async {
//     final usersSnap = await firestore
//         .collection("users")
//         .where("course", isEqualTo: widget.course)
//         .where("role", isEqualTo: "student")
//         .get();

//     final attendanceSnap = await firestore
//         .collection("attendance")
//         .where("sessionId", isEqualTo: widget.sessionId)
//         .get();

//     setState(() {
//       students = usersSnap.docs
//           .map((e) => {"id": e.id, ...e.data()})
//           .toList();

//       attendedIds = attendanceSnap.docs
//           .map((e) => e['studentId'] as String)
//           .toList();
//     });
//   }

//   /// =========================
//   /// ✍️ MANUAL MARK
//   /// =========================
//   Future<void> markAttendance(String studentId, String email) async {
//     await firestore.collection("attendance").add({
//       "studentId": studentId,
//       "studentEmail": email,
//       "sessionId": widget.sessionId,
//       "time": Timestamp.now(),
//     });

//     loadData();
//   }

//   /// =========================
//   /// 📄 EXPORT PDF
//   /// =========================
//   Future<void> exportPDF() async {
//     final pdf = pw.Document();

//     pdf.addPage(
//       pw.Page(
//         build: (context) {
//           return pw.Column(
//             crossAxisAlignment: pw.CrossAxisAlignment.start,
//             children: [
//               pw.Text("Attendance Report",
//                   style: pw.TextStyle(fontSize: 20)),
//               pw.SizedBox(height: 10),
//               pw.Text("Course: ${widget.course}"),
//               pw.Text("Session: ${widget.sessionId}"),
//               pw.SizedBox(height: 20),

//               pw.Table.fromTextArray(
//                 headers: ["Email", "Status"],
//                 data: students.map((s) {
//                   final attended = attendedIds.contains(s['id']);
//                   return [
//                     s['email'],
//                     attended ? "Present" : "Absent"
//                   ];
//                 }).toList(),
//               ),
//             ],
//           );
//         },
//       ),
//     );

//     await Printing.layoutPdf(
//       onLayout: (format) async => pdf.save(),
//     );
//   }

//   /// =========================
//   /// 📊 STATS
//   /// =========================
//   int get total => students.length;
//   int get attended => attendedIds.length;
//   int get absent => total - attended;

//   /// =========================
//   /// 📦 BUILD
//   /// =========================
//   @override
//   Widget build(BuildContext context) {
//     final filtered = students.where((s) {
//       return s['email']
//           .toString()
//           .toLowerCase()
//           .contains(search.toLowerCase());
//     }).toList();

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Session Attendance"),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.picture_as_pdf),
//             onPressed: exportPDF,
//           )
//         ],
//       ),

//       body: Column(
//         children: [
//           /// 🔍 SEARCH
//           Padding(
//             padding: const EdgeInsets.all(10),
//             child: TextField(
//               decoration: const InputDecoration(
//                 hintText: "Search student...",
//                 prefixIcon: Icon(Icons.search),
//               ),
//               onChanged: (v) => setState(() => search = v),
//             ),
//           ),

//           /// 📊 STATS CARDS
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//             children: [
//               statCard("Total", total, Colors.blue),
//               statCard("Present", attended, Colors.green),
//               statCard("Absent", absent, Colors.red),
//             ],
//           ),

//           const SizedBox(height: 10),

//           /// 📋 LIST
//           Expanded(
//             child: ListView.builder(
//               itemCount: filtered.length,
//               itemBuilder: (context, i) {
//                 final s = filtered[i];
//                 final isPresent = attendedIds.contains(s['id']);

//                 return ListTile(
//                   title: Text(s['email']),
//                   trailing: isPresent
//                       ? const Chip(
//                           label: Text("Present"),
//                           backgroundColor: Colors.green,
//                         )
//                       : ElevatedButton(
//                           child: const Text("Mark"),
//                           onPressed: () => markAttendance(
//                             s['id'],
//                             s['email'],
//                           ),
//                         ),
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget statCard(String title, int value, Color color) {
//     return Card(
//       child: Container(
//         width: 100,
//         padding: const EdgeInsets.all(10),
//         child: Column(
//           children: [
//             Text("$value",
//                 style: const TextStyle(
//                     fontWeight: FontWeight.bold, fontSize: 18)),
//             Text(title),
//           ],
//         ),
//       ),
//     );
//   }
// }


import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class AttendanceSessionScreen extends StatefulWidget {
  final String sessionId;
  final String course;

  const AttendanceSessionScreen({
    super.key,
    required this.sessionId,
    required this.course,
  });

  @override
  State<AttendanceSessionScreen> createState() =>
      _AttendanceSessionScreenState();
}

class _AttendanceSessionScreenState extends State<AttendanceSessionScreen> {
  final firestore = FirebaseFirestore.instance;

  String search = "";

  // =========================
  // 📊 FETCH STUDENTS + ATTENDANCE
  // =========================
  Stream<Map<String, dynamic>> dataStream() async* {
    while (true) {
      final studentsSnap =
          await firestore.collection("users").where("role", isEqualTo: "student").get();

      final attendanceSnap = await firestore
          .collection("attendance")
          .where("sessionId", isEqualTo: widget.sessionId)
          .get();

      final attendanceIds =
          attendanceSnap.docs.map((e) => e['studentId']).toSet();

      yield {
        "students": studentsSnap.docs,
        "attendance": attendanceIds,
      };

      await Future.delayed(const Duration(seconds: 3));
    }
  }

  // =========================
  // ✅ TOGGLE ATTENDANCE
  // =========================
  Future<void> toggleAttendance(
      String studentId, String email, bool isPresent) async {
    final existing = await firestore
        .collection("attendance")
        .where("sessionId", isEqualTo: widget.sessionId)
        .where("studentId", isEqualTo: studentId)
        .get();

    if (isPresent) {
      // remove
      for (var doc in existing.docs) {
        await doc.reference.delete();
      }
    } else {
      // add
      await firestore.collection("attendance").add({
        "studentId": studentId,
        "studentEmail": email,
        "sessionId": widget.sessionId,
        "time": Timestamp.now(),
      });
    }
  }

  // =========================
  // 📄 EXPORT PDF
  // =========================
  Future<void> exportPDF(
      List<QueryDocumentSnapshot> students, Set attendanceIds) async {
    final pdf = pw.Document();

    final lecturer = FirebaseAuth.instance.currentUser;

    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Text("ATTENDANCE REPORT",
              style:
                  pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),

          pw.SizedBox(height: 10),

          pw.Text("Course: ${widget.course}"),
          pw.Text("Lecturer: ${lecturer?.email ?? ""}"),
          pw.Text("Date: ${DateTime.now()}"),

          pw.SizedBox(height: 20),

          pw.Table(
            border: pw.TableBorder.all(),
            children: [
              pw.TableRow(children: [
                pw.Padding(
                    padding: const pw.EdgeInsets.all(5),
                    child: pw.Text("Student")),
                pw.Padding(
                    padding: const pw.EdgeInsets.all(5),
                    child: pw.Text("Status")),
              ]),
              ...students.map((s) {
                final isPresent = attendanceIds.contains(s.id);

                return pw.TableRow(children: [
                  pw.Padding(
                      padding: const pw.EdgeInsets.all(5),
                      child: pw.Text(s['email'] ?? "")),
                  pw.Padding(
                      padding: const pw.EdgeInsets.all(5),
                      child: pw.Text(isPresent ? "Present" : "Absent")),
                ]);
              })
            ],
          ),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  // =========================
  // 📊 PIE CHART
  // =========================
  Widget pieChart(int present, int absent) {
    return SizedBox(
      height: 200,
      child: PieChart(
        PieChartData(
          sections: [
            PieChartSectionData(
              value: present.toDouble(),
              title: "Present",
            ),
            PieChartSectionData(
              value: absent.toDouble(),
              title: "Absent",
            ),
          ],
        ),
      ),
    );
  }

  // =========================
  // 📦 BUILD
  // =========================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.course),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () async {
              final data = await dataStream().first;
              await exportPDF(
                data['students'],
                data['attendance'],
              );
            },
          )
        ],
      ),
      body: StreamBuilder<Map<String, dynamic>>(
        stream: dataStream(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final students = snapshot.data!['students'] as List;
          final attendanceIds =
              snapshot.data!['attendance'] as Set<String>;

          final filtered = students.where((s) {
            return (s['email'] ?? "")
                .toLowerCase()
                .contains(search.toLowerCase());
          }).toList();

          final present = attendanceIds.length;
          final total = students.length;
          final absent = total - present;

          return Column(
            children: [
              // =========================
              // 📊 STATS CARDS
              // =========================
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _card("Total", total.toString()),
                    _card("Present", present.toString()),
                    _card("Absent", absent.toString()),
                  ],
                ),
              ),

              pieChart(present, absent),

              // =========================
              // 🔍 SEARCH
              // =========================
              Padding(
                padding: const EdgeInsets.all(10),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: "Search student...",
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => search = v),
                ),
              ),

              // =========================
              // 📋 LIST
              // =========================
              Expanded(
                child: ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final s = filtered[i];
                    final isPresent = attendanceIds.contains(s.id);

                    return Card(
                      child: ListTile(
                        title: Text(s['email'] ?? "No Email"),
                        trailing: Switch(
                          value: isPresent,
                          onChanged: (_) => toggleAttendance(
                            s.id,
                            s['email'],
                            isPresent,
                          ),
                        ),
                        subtitle: Text(
                          isPresent ? "Present" : "Absent",
                          style: TextStyle(
                            color:
                                isPresent ? Colors.green : Colors.red,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _card(String title, String value) {
    return Card(
      child: Container(
        padding: const EdgeInsets.all(12),
        width: 100,
        child: Column(
          children: [
            Text(value,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 18)),
            Text(title),
          ],
        ),
      ),
    );
  }
}