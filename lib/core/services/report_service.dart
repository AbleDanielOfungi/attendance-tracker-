import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ReportService {
  static final firestore = FirebaseFirestore.instance;
  static final lecturerId = FirebaseAuth.instance.currentUser!.uid;

  // =========================
  // 📊 GENERATE GLOBAL REPORT
  // =========================
  static Future<void> generateGlobalReport() async {
    final sessionsSnap = await firestore
        .collection("sessions")
        .where("lecturerId", isEqualTo: lecturerId)
        .get();

    final attendanceSnap =
        await firestore.collection("attendance").get();

    final studentsSnap = await firestore
        .collection("users")
        .where("role", isEqualTo: "student")
        .get();

    final sessions = sessionsSnap.docs;
    final attendance = attendanceSnap.docs;
    final students = studentsSnap.docs;

    Map<String, int> courseStats = {};

    for (var s in sessions) {
      final course = s['course'] ?? "Unknown";

      final count = attendance
          .where((a) => a['sessionId'] == s.id)
          .length;

      courseStats[course] = (courseStats[course] ?? 0) + count;
    }

    final totalAttendance = attendance.length;
    final totalStudents = students.length;
    final totalSessions = sessions.length;

    final attendanceRate = totalStudents == 0
        ? 0
        : (totalAttendance / (totalStudents * totalSessions)) * 100;

    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          // =========================
          // 🏷 HEADER
          // =========================
          pw.Text(
            "Attendance Global Report",
            style: pw.TextStyle(
              fontSize: 24,
              fontWeight: pw.FontWeight.bold,
            ),
          ),

          pw.SizedBox(height: 10),

          pw.Text("Lecturer ID: $lecturerId"),
          pw.Text("Generated: ${DateTime.now()}"),

          pw.Divider(),

          // =========================
          // 📊 SUMMARY CARDS
          // =========================
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              _card("Students", totalStudents),
              _card("Sessions", totalSessions),
              _card("Attendance", totalAttendance),
            ],
          ),

          pw.SizedBox(height: 20),

          pw.Text(
            "Attendance Rate: ${attendanceRate.toStringAsFixed(2)}%",
            style: pw.TextStyle(fontSize: 16),
          ),

          pw.SizedBox(height: 20),

          // =========================
          // 📈 COURSE TABLE
          // =========================
          pw.Text(
            "Per Course Breakdown",
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),

          pw.Table.fromTextArray(
            headers: ["Course", "Attendance Count"],
            data: courseStats.entries
                .map((e) => [e.key, e.value.toString()])
                .toList(),
          ),

          pw.SizedBox(height: 20),

          // =========================
          // 📊 SIMPLE BAR VISUAL
          // =========================
          pw.Text(
            "Visual Overview",
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),

          pw.SizedBox(height: 10),

          ...courseStats.entries.map((e) {
            final width = (e.value.toDouble() * 2).clamp(10, 300);

            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(e.key),
                pw.Container(
                  height: 10,
                  width: 30,
                  color: PdfColors.blue,
                ),
                pw.SizedBox(height: 5),
              ],
            );
          }),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }

  // =========================
  // 🧱 CARD WIDGET
  // =========================
  static pw.Widget _card(String title, int value) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(),
      ),
      child: pw.Column(
        children: [
          pw.Text("$value",
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.Text(title),
        ],
      ),
    );
  }
}