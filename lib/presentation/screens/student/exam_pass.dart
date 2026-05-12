import 'package:attendance_app/presentation/screens/login_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ExaminationPassScreen extends StatefulWidget {
  const ExaminationPassScreen({super.key});

  @override
  State<ExaminationPassScreen> createState() => _ExaminationPassScreenState();
}

class _ExaminationPassScreenState extends State<ExaminationPassScreen> {
  final firestore = FirebaseFirestore.instance;
  final user = FirebaseAuth.instance.currentUser!;

  bool loading = true;

  List<Map<String, dynamic>> courseResults = [];

  double totalPercentage = 0;
  int attendedSessions = 0;
  int totalSessions = 0;

  @override
  void initState() {
    super.initState();
    loadExamData();
  }

  String extractName(String email) {
    return email.split("@").first;
  }

  Future<void> loadExamData() async {
    setState(() => loading = true);

    /// student attendance
    final attendanceSnap = await firestore
        .collection("attendance")
        .where("studentId", isEqualTo: user.uid)
        .get();

    final attendanceDocs = attendanceSnap.docs;

    /// all sessions
    final sessionsSnap = await firestore.collection("sessions").get();

    Map<String, List<String>> courseSessions = {};
    Map<String, int> attendedPerCourse = {};

    for (var s in sessionsSnap.docs) {
      final data = s.data();
      final course = data["course"] ?? "Unknown";

      courseSessions.putIfAbsent(course, () => []);
      courseSessions[course]!.add(s.id);
    }

    /// count attendance
    for (var a in attendanceDocs) {
      final data = a.data();
      final sessionId = data["sessionId"];

      for (var entry in courseSessions.entries) {
        if (entry.value.contains(sessionId)) {
          attendedPerCourse[entry.key] =
              (attendedPerCourse[entry.key] ?? 0) + 1;
        }
      }
    }

    List<Map<String, dynamic>> results = [];

    int totalAtt = 0;
    int totalSess = 0;

    for (var entry in courseSessions.entries) {
      final course = entry.key;
      final total = entry.value.length;
      final attended = attendedPerCourse[course] ?? 0;

      final percent = total == 0 ? 0.0 : (attended / total) * 100;

      results.add({
        "course": course,
        "attended": attended,
        "total": total,
        "percentage": percent,
      });

      totalAtt += attended;
      totalSess += total;
    }

    final overall = totalSess == 0 ? 0.0 : (totalAtt / totalSess) * 100;

    setState(() {
      courseResults = results;
      attendedSessions = totalAtt;
      totalSessions = totalSess;
      totalPercentage = overall;
      loading = false;
    });
  }

  Future<void> generateExamPass() async {
    final pdf = pw.Document();

    final studentName = extractName(user.email ?? "");

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Center(
            child: pw.Text(
              "OFFICIAL EXAMINATION PASS",
              style: pw.TextStyle(
                fontSize: 24,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),

          pw.SizedBox(height: 20),

          pw.Text("Student Name: $studentName"),
          pw.Text("Email: ${user.email}"),
          pw.Text(
              "Overall Attendance: ${totalPercentage.toStringAsFixed(1)}%"),
          pw.Text(
            totalPercentage >= 75
                ? "STATUS: ELIGIBLE"
                : "STATUS: NOT ELIGIBLE",
            style: pw.TextStyle(
              color: totalPercentage >= 75
                  ? PdfColors.green
                  : PdfColors.red,
              fontWeight: pw.FontWeight.bold,
            ),
          ),

          pw.SizedBox(height: 20),

          pw.Text(
            "Course Attendance Summary",
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
            ),
          ),

          pw.SizedBox(height: 10),

          pw.Table.fromTextArray(
            headers: [
              "Course",
              "Attended",
              "Total",
              "%"
            ],
            data: courseResults.map((e) {
              return [
                e["course"],
                e["attended"].toString(),
                e["total"].toString(),
                e["percentage"].toStringAsFixed(1),
              ];
            }).toList(),
          ),

          pw.SizedBox(height: 20),

          pw.Text("Generated on: ${DateTime.now()}"),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }

  Widget statCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(5),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(.10),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Text(title),
          ],
        ),
      ),
    );
  }

  Widget courseCard(Map<String, dynamic> data) {
    final percent = data["percentage"] as double;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      child: ListTile(
        title: Text(data["course"]),
        subtitle: Text(
          "Attended ${data["attended"]}/${data["total"]} • ${percent.toStringAsFixed(1)}%",
        ),
        trailing: Icon(
          percent >= 75 ? Icons.check_circle : Icons.warning,
          color: percent >= 75 ? Colors.green : Colors.red,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final eligible = totalPercentage >= 75;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Examination Pass"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: loadExamData,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (_) => const LoginScreen(),
                ),
                (route) => false,
              );
            },
          ),
        ],
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  /// HEADER
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.blue,
                          Colors.indigo,
                        ],
                      ),
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(25),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Examination Eligibility",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          extractName(user.email ?? ""),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          user.email ?? "",
                          style: const TextStyle(
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  /// stats
                  Row(
                    children: [
                      statCard(
                        "Attended",
                        attendedSessions.toString(),
                        Icons.check,
                        Colors.green,
                      ),
                      statCard(
                        "Total",
                        totalSessions.toString(),
                        Icons.school,
                        Colors.blue,
                      ),
                      statCard(
                        "Overall",
                        "${totalPercentage.toStringAsFixed(1)}%",
                        Icons.percent,
                        Colors.orange,
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Container(
                    margin: const EdgeInsets.all(12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: eligible
                          ? Colors.green.withOpacity(.10)
                          : Colors.red.withOpacity(.10),
                      borderRadius:
                          BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          eligible
                              ? Icons.check_circle
                              : Icons.cancel,
                          color: eligible
                              ? Colors.green
                              : Colors.red,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            eligible
                                ? "You qualify for examinations."
                                : "You need at least 75% attendance.",
                            style: TextStyle(
                              fontWeight:
                                  FontWeight.bold,
                              color: eligible
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12,
                    ),
                    child: Align(
                      alignment:
                          Alignment.centerLeft,
                      child: Text(
                        "Course Breakdown",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  ...courseResults.map(courseCard),

                  const SizedBox(height: 20),

                  if (eligible)
                    Padding(
                      padding:
                          const EdgeInsets.all(12),
                      child: SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton.icon(
                          icon: const Icon(
                              Icons.picture_as_pdf),
                          label: const Text(
                            "Generate Exam Pass",
                          ),
                          onPressed:
                              generateExamPass,
                        ),
                      ),
                    ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }
}