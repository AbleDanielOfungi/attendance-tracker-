

// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:fl_chart/fl_chart.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;
// import 'package:printing/printing.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// class AttendanceRegisterScreen extends StatefulWidget {
//   final String course;
//   final String sessionId;

//   const AttendanceRegisterScreen({
//     super.key,
//     required this.course,
//     required this.sessionId,
//   });

//   @override
//   State<AttendanceRegisterScreen> createState() =>
//       _AttendanceRegisterScreenState();
// }

// class _AttendanceRegisterScreenState extends State<AttendanceRegisterScreen> {
//   final firestore = FirebaseFirestore.instance;

//   String search = "";

//   // =========================
//   // 👥 STUDENTS STREAM
//   // =========================
//   Stream<List<Map<String, dynamic>>> studentsStream() {
//     return firestore
//         .collection("users")
//         .where("role", isEqualTo: "student")
//         .snapshots()
//         .map(
//           (snap) => snap.docs.map((d) => {"id": d.id, ...d.data()}).toList(),
//         );
//   }

//   // =========================
//   // 📌 PRESENT STUDENTS
//   // =========================
//   Future<Set<String>> getPresentStudents() async {
//     final snap = await firestore
//         .collection("attendance")
//         .where("sessionId", isEqualTo: widget.sessionId)
//         .get();

//     return snap.docs.map((e) => e['studentId'] as String).toSet();
//   }

//   // =========================
//   // ✍️ TOGGLE ATTENDANCE
//   // =========================
//   Future<void> toggle(String studentId, bool present) async {
//     final col = firestore.collection("attendance");

//     final existing = await col
//         .where("sessionId", isEqualTo: widget.sessionId)
//         .where("studentId", isEqualTo: studentId)
//         .get();

//     if (present && existing.docs.isEmpty) {
//       await col.add({
//         "sessionId": widget.sessionId,
//         "studentId": studentId,
//         "time": Timestamp.now(),
//         "manual": true,
//       });
//     }

//     if (!present && existing.docs.isNotEmpty) {
//       await col.doc(existing.docs.first.id).delete();
//     }

//     setState(() {});
//   }

//   // =========================
//   // 📊 PIE CHART
//   // =========================
//   Widget chart(int present, int absent) {
//     return SizedBox(
//       height: 220,
//       child: PieChart(
//         PieChartData(
//           sections: [
//             PieChartSectionData(
//               value: present.toDouble(),
//               title: "Present",
//               color: Colors.green,
//               radius: 80,
//             ),
//             PieChartSectionData(
//               value: absent.toDouble(),
//               title: "Absent",
//               color: Colors.red,
//               radius: 80,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // =========================
//   // 📄 PDF EXPORT
//   // =========================
//   Future<void> exportPDF(
//     List<Map<String, dynamic>> students,
//     Set<String> presentSet,
//   ) async {
//     final pdf = pw.Document();

//     final lecturerEmail = FirebaseAuth.instance.currentUser?.email ?? "Unknown";

//     final present = students
//         .where((s) => presentSet.contains(s['id']))
//         .toList();
//     final absent = students
//         .where((s) => !presentSet.contains(s['id']))
//         .toList();

//     pdf.addPage(
//       pw.MultiPage(
//         build: (context) => [
//           pw.Header(
//             level: 0,
//             child: pw.Text(
//               "Attendance Report",
//               style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
//             ),
//           ),

//           pw.Text("Course: ${widget.course}"),
//           pw.Text("Session ID: ${widget.sessionId}"),
//           pw.Text("Lecturer: $lecturerEmail"),
//           pw.Text("Date: ${DateTime.now()}"),

//           pw.SizedBox(height: 20),

//           pw.Text(
//             "Summary",
//             style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
//           ),

//           pw.Text("Total: ${students.length}"),
//           pw.Text("Present: ${present.length}"),
//           pw.Text("Absent: ${absent.length}"),

//           pw.SizedBox(height: 20),

//           pw.Text(
//             "Present Students",
//             style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
//           ),

//           pw.Table.fromTextArray(
//             headers: ["Name", "Email"],
//             data: present
//                 .map((s) => [s['name'] ?? "", s['email'] ?? ""])
//                 .toList(),
//           ),

//           pw.SizedBox(height: 20),

//           pw.Text(
//             "Absent Students",
//             style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
//           ),

//           pw.Table.fromTextArray(
//             headers: ["Name", "Email"],
//             data: absent
//                 .map((s) => [s['name'] ?? "", s['email'] ?? ""])
//                 .toList(),
//           ),
//         ],
//       ),
//     );

//     await Printing.layoutPdf(onLayout: (format) async => pdf.save());
//   }

//   // =========================
//   // 📦 BUILD
//   // =========================
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Attendance - ${widget.course}"),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.picture_as_pdf),
//             onPressed: () async {
//               final students = await studentsStream().first;
//               final presentSet = await getPresentStudents();
//               await exportPDF(students, presentSet);
//             },
//           ),
//         ],
//       ),

//       body: StreamBuilder<List<Map<String, dynamic>>>(
//         stream: studentsStream(),
//         builder: (context, snapshot) {
//           if (!snapshot.hasData) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           final students = snapshot.data!
//               .where(
//                 (s) => s['name'].toString().toLowerCase().contains(
//                   search.toLowerCase(),
//                 ), 
//               )
//               .toList();

//           return FutureBuilder<Set<String>>(
//             future: getPresentStudents(),
//             builder: (context, snap) {
//               final presentSet = snap.data ?? {};

//               final presentCount = presentSet.length;
//               final absentCount = students.length - presentCount;

//               return Column(
//                 children: [
//                   // 🔍 SEARCH
//                   Padding(
//                     padding: const EdgeInsets.all(10),
//                     child: TextField(
//                       decoration: const InputDecoration(
//                         hintText: "Search student...",
//                         prefixIcon: Icon(Icons.search),
//                       ),
//                       onChanged: (v) => setState(() => search = v),
//                     ),
//                   ),

//                   // 📊 CHART
//                   chart(presentCount, absentCount),

//                   Padding(
//                     padding: const EdgeInsets.all(8),
//                     child: Text(
//                       "Total: ${students.length} | Present: $presentCount | Absent: $absentCount",
//                     ),
//                   ),

//                   // 👥 LIST
//                   Expanded(
//                     child: ListView.builder(
//                       itemCount: students.length,
//                       itemBuilder: (context, i) {
//                         final s = students[i];
//                         final isPresent = presentSet.contains(s['id']);

//                         return Card(
//                           child: ListTile(
//                             leading: CircleAvatar(
//                               child: Text((s['name'] ?? "S")[0]),
//                             ),
//                             title: Text(s['name'] ?? ""),
//                             subtitle: Text(s['email'] ?? ""),

//                             trailing: Row(
//                               mainAxisSize: MainAxisSize.min,
//                               children: [
//                                 Text(
//                                   isPresent ? "Present" : "Absent",
//                                   style: TextStyle(
//                                     color: isPresent
//                                         ? Colors.green
//                                         : Colors.red,
//                                   ),
//                                 ),
//                                 Switch(
//                                   value: isPresent,
//                                   onChanged: (v) => toggle(s['id'], v),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                 ],
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }


import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AttendanceRegisterScreen extends StatefulWidget {
  final String course;
  final String sessionId;

  const AttendanceRegisterScreen({
    super.key,
    required this.course,
    required this.sessionId,
  });

  @override
  State<AttendanceRegisterScreen> createState() =>
      _AttendanceRegisterScreenState();
}

class _AttendanceRegisterScreenState
    extends State<AttendanceRegisterScreen> {
  final firestore = FirebaseFirestore.instance;

  String search = "";

  // =========================
  // 👤 FORMAT NAME
  // =========================
  String formatName(Map<String, dynamic> s) {
    if (s['name'] != null && s['name'].toString().isNotEmpty) {
      return s['name'];
    }
    if (s['email'] != null) {
      return s['email'].toString().split("@")[0];
    }
    return "Student";
  }

  // =========================
  // 🎨 AVATAR COLOR
  // =========================
  Color avatarColor(String name) {
    final colors = [
      Colors.blue,
      Colors.indigo,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.teal,
    ];
    return colors[name.length % colors.length];
  }

  // =========================
  // 👥 STUDENTS STREAM
  // =========================
  Stream<List<Map<String, dynamic>>> studentsStream() {
    return firestore
        .collection("users")
        .where("role", isEqualTo: "student")
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => {"id": d.id, ...d.data()}).toList());
  }

  // =========================
  // 📌 PRESENT STUDENTS
  // =========================
  Future<Set<String>> getPresentStudents() async {
    final snap = await firestore
        .collection("attendance")
        .where("sessionId", isEqualTo: widget.sessionId)
        .get();

    return snap.docs.map((e) => e['studentId'] as String).toSet();
  }

  // =========================
  // ✍️ TOGGLE ATTENDANCE
  // =========================
  Future<void> toggle(String studentId, bool present) async {
    final col = firestore.collection("attendance");

    final existing = await col
        .where("sessionId", isEqualTo: widget.sessionId)
        .where("studentId", isEqualTo: studentId)
        .get();

    if (present && existing.docs.isEmpty) {
      await col.add({
        "sessionId": widget.sessionId,
        "studentId": studentId,
        "time": Timestamp.now(),
        "manual": true,
      });
    }

    if (!present && existing.docs.isNotEmpty) {
      await col.doc(existing.docs.first.id).delete();
    }

    setState(() {});
  }

  // =========================
  // 📊 PIE CHART
  // =========================
  Widget chart(int present, int absent) {
    return SizedBox(
      height: 220,
      child: PieChart(
        PieChartData(
          sections: [
            PieChartSectionData(
              value: present.toDouble(),
              title: "Present",
              color: Colors.green,
              radius: 80,
            ),
            PieChartSectionData(
              value: absent.toDouble(),
              title: "Absent",
              color: Colors.red,
              radius: 80,
            ),
          ],
        ),
      ),
    );
  }

  // =========================
  // 📄 PDF EXPORT
  // =========================
  Future<void> exportPDF(
      List<Map<String, dynamic>> students,
      Set<String> presentSet) async {
    final pdf = pw.Document();

    final lecturerEmail =
        FirebaseAuth.instance.currentUser?.email ?? "Unknown";

    final present = students
        .where((s) => presentSet.contains(s['id']))
        .toList();
    final absent = students
        .where((s) => !presentSet.contains(s['id']))
        .toList();

    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Text("Attendance Report",
              style:
                  pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),

          pw.Text("Course: ${widget.course}"),
          pw.Text("Lecturer: $lecturerEmail"),
          pw.Text("Date: ${DateTime.now()}"),

          pw.SizedBox(height: 20),

          pw.Text("Total: ${students.length}"),
          pw.Text("Present: ${present.length}"),
          pw.Text("Absent: ${absent.length}"),

          pw.SizedBox(height: 20),

          pw.Text("Present Students",
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),

          pw.Table.fromTextArray(
            headers: ["Name"],
            data: present.map((s) => [formatName(s)]).toList(),
          ),

          pw.SizedBox(height: 20),

          pw.Text("Absent Students",
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),

          pw.Table.fromTextArray(
            headers: ["Name"],
            data: absent.map((s) => [formatName(s)]).toList(),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  // =========================
  // 📦 BUILD
  // =========================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Attendance - ${widget.course}"),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () async {
              final students = await studentsStream().first;
              final presentSet = await getPresentStudents();
              await exportPDF(students, presentSet);
            },
          ),
        ],
      ),

      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: studentsStream(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final allStudents = snapshot.data!;

          return FutureBuilder<Set<String>>(
            future: getPresentStudents(),
            builder: (context, snap) {
              final presentSet = snap.data ?? {};

              // 🔍 FILTER + SAFE SEARCH
              final students = allStudents.where((s) {
                final name =
                    formatName(s).toLowerCase();
                return name.contains(search.toLowerCase());
              }).toList();

              // ✅ SORT PRESENT FIRST
              students.sort((a, b) {
                final aPresent = presentSet.contains(a['id']);
                final bPresent = presentSet.contains(b['id']);
                return (bPresent ? 1 : 0) - (aPresent ? 1 : 0);
              });

              final presentCount = presentSet.length;
              final absentCount = students.length - presentCount;

              final percent = students.isEmpty
                  ? 0
                  : ((presentCount / students.length) * 100);

              return Column(
                children: [
                  // 🔍 SEARCH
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

                  // 📊 CHART
                  chart(presentCount, absentCount),

                  // 📈 SUMMARY
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(
                      "Total: ${students.length} | Present: $presentCount | Absent: $absentCount | ${percent.toStringAsFixed(1)}%",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),

                  // 👥 LIST
                  Expanded(
                    child: ListView.builder(
                      itemCount: students.length,
                      itemBuilder: (context, i) {
                        final s = students[i];
                        final name = formatName(s);
                        final isPresent =
                            presentSet.contains(s['id']);

                        return Card(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: avatarColor(name),
                              child: Text(
                                name.isNotEmpty
                                    ? name[0].toUpperCase()
                                    : "S",
                                style:
                                    const TextStyle(color: Colors.white),
                              ),
                            ),

                            title: Text(name),

                            subtitle: Text(
                              isPresent
                                  ? "Present"
                                  : "Absent",
                              style: TextStyle(
                                color: isPresent
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            ),

                            trailing: Switch(
                              value: isPresent,
                              onChanged: (v) =>
                                  toggle(s['id'], v),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}