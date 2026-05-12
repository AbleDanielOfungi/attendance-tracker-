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




// static String formatNameFromEmail(String email) {
//   final base = email.split("@").first;

//   return base
//       .replaceAll(".", " ")
//       .replaceAll("_", " ")
//       .split(" ")
//       .map((word) =>
//           word.isEmpty ? "" : word[0].toUpperCase() + word.substring(1))
//       .join(" ");
// }

// static Future<void> generateLecturerReport({
//   required String type, // weekly | monthly
// }) async {
//   final now = DateTime.now();

//   DateTime startDate;
//   if (type == "weekly") {
//     startDate = now.subtract(const Duration(days: 7));
//   } else {
//     startDate = DateTime(now.year, now.month - 1, now.day);
//   }

//   // =========================
//   // 👤 LECTURER DETAILS
//   // =========================
//   final lecturerDoc =
//       await firestore.collection("users").doc(lecturerId).get();

//   final lecturerData = lecturerDoc.data() ?? {};
//   final lecturerEmail = lecturerData['email'] ?? "N/A";

//   final lecturerName = lecturerData['name'] != null
//       ? lecturerData['name']
//       : formatNameFromEmail(lecturerEmail);

//   // =========================
//   // 📦 FETCH DATA
//   // =========================
//   final sessionsSnap = await firestore
//       .collection("sessions")
//       .where("lecturerId", isEqualTo: lecturerId)
//       .get();

//   final attendanceSnap =
//       await firestore.collection("attendance").get();

//   final studentsSnap = await firestore
//       .collection("users")
//       .where("role", isEqualTo: "student")
//       .get();

//   final sessions = sessionsSnap.docs;
//   final attendance = attendanceSnap.docs;
//   final students = studentsSnap.docs;

//   // =========================
//   // 🧠 STUDENT MAP
//   // =========================
//   Map<String, Map<String, String>> studentMap = {};

//   for (var s in students) {
//     final data = s.data() as Map<String, dynamic>;
//     final email = data['email'] ?? "";

//     studentMap[s.id] = {
//       "name": data['name'] != null
//           ? data['name']
//           : formatNameFromEmail(email),
//       "email": email,
//     };
//   }

//   // =========================
//   // 📊 FILTER SESSIONS
//   // =========================
//   final filteredSessions = sessions.where((s) {
//     final data = s.data() as Map<String, dynamic>;

//     if (!data.containsKey('startTime')) return false;

//     final time = (data['startTime'] as Timestamp).toDate();
//     return time.isAfter(startDate);
//   }).toList();

//   // =========================
//   // 📊 STATS
//   // =========================
//   Map<String, int> courseStats = {};
//   Map<String, int> studentStats = {};

//   for (var s in filteredSessions) {
//     final data = s.data() as Map<String, dynamic>;

//     String course = "Unknown Course";

//     // ✅ FIX: fallback to timetable
//     if (data.containsKey('course')) {
//       course = data['course'];
//     } else if (data.containsKey('timetableId')) {
//       final tt = await firestore
//           .collection("timetables")
//           .doc(data['timetableId'])
//           .get();

//       if (tt.exists) {
//         final ttData = tt.data()!;
//         course = ttData['course'] ?? "Unknown Course";
//       }
//     }

//     final sessionAttendance = attendance.where(
//       (a) => a['sessionId'] == s.id,
//     );

//     courseStats[course] =
//         (courseStats[course] ?? 0) + sessionAttendance.length;

//     for (var a in sessionAttendance) {
//       final studentId = a['studentId'];

//       studentStats[studentId] =
//           (studentStats[studentId] ?? 0) + 1;
//     }
//   }

//   // =========================
//   // 🥇 SORT STUDENTS
//   // =========================
//   final sortedStudents = studentStats.entries.toList()
//     ..sort((a, b) => b.value.compareTo(a.value));

//   // =========================
//   // 📄 BUILD PDF
//   // =========================
//   final pdf = pw.Document();

//   pdf.addPage(
//     pw.MultiPage(
//       build: (context) => [
//         // HEADER
//         pw.Text(
//           "${type.toUpperCase()} ATTENDANCE REPORT",
//           style: pw.TextStyle(
//             fontSize: 22,
//             fontWeight: pw.FontWeight.bold,
//           ),
//         ),

//         pw.SizedBox(height: 10),

//         pw.Text("Lecturer: $lecturerName"),
//         pw.Text("Email: $lecturerEmail"),
//         pw.Text("Generated: ${DateTime.now()}"),

//         pw.Divider(),

//         // =========================
//         // 📊 COURSE TABLE
//         // =========================
//         pw.Text(
//           "Course Performance",
//           style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
//         ),

//         pw.Table.fromTextArray(
//           headers: ["Course", "Attendance"],
//           data: courseStats.entries
//               .map((e) => [e.key, e.value.toString()])
//               .toList(),
//         ),

//         pw.SizedBox(height: 20),

//         // =========================
//         // 🥇 TOP STUDENTS
//         // =========================
//         pw.Text(
//           "Top Attending Students",
//           style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
//         ),

//         pw.Table.fromTextArray(
//           headers: ["Student Name", "Sessions Attended"],
//           data: sortedStudents.take(10).map((e) {
//             final student = studentMap[e.key];

//             return [
//               student?['name'] ?? "Unknown",
//               e.value.toString(),
//             ];
//           }).toList(),
//         ),

//         pw.SizedBox(height: 20),

//         // =========================
//         // 📊 VISUAL BARS
//         // =========================
//         pw.Text(
//           "Course Distribution",
//           style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
//         ),

//         ...courseStats.entries.map((e) {
//           return pw.Column(
//             crossAxisAlignment: pw.CrossAxisAlignment.start,
//             children: [
//               pw.Text(e.key),
//               pw.Container(
//                 height: 8,
//                 width: (e.value * 5).toDouble().clamp(20, 300),
//                 color: PdfColors.blue,
//               ),
//               pw.SizedBox(height: 6),
//             ],
//           );
//         }),

//         pw.SizedBox(height: 30),

//         // =========================
//         // ✍️ SIGNATURE
//         // =========================
//         pw.Align(
//           alignment: pw.Alignment.centerRight,
//           child: pw.Text("Signed: $lecturerName"),
//         ),
//       ],
//     ),
//   );

//   await Printing.layoutPdf(
//     onLayout: (format) async => pdf.save(),
//   );
// }

static String formatNameFromEmail(String email) {
  final base = email.split("@").first;

  return base
      .replaceAll(".", " ")
      .replaceAll("_", " ")
      .split(" ")
      .map((word) =>
          word.isEmpty ? "" : word[0].toUpperCase() + word.substring(1))
      .join(" ");
}

static Future<void> generateLecturerReport({
  required String type,
}) async {
  final now = DateTime.now();

  DateTime startDate =
      type == "weekly"
          ? now.subtract(const Duration(days: 7))
          : DateTime(now.year, now.month - 1, now.day);

  // =========================
  // 👤 LECTURER
  // =========================
  final lecturerDoc =
      await firestore.collection("users").doc(lecturerId).get();

  final lecturerData = lecturerDoc.data() ?? {};
  final lecturerEmail = lecturerData['email'] ?? "N/A";

  final lecturerName = lecturerData['name'] ??
      formatNameFromEmail(lecturerEmail);

  // =========================
  // 📦 DATA
  // =========================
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

  // =========================
  // 🧠 STUDENTS MAP
  // =========================
  Map<String, String> studentNames = {};

  for (var s in students) {
    final data = s.data();
    final email = data['email'] ?? "";

    studentNames[s.id] =
        data['name'] ?? formatNameFromEmail(email);
  }

  // =========================
  // 📊 FILTER
  // =========================
  final filteredSessions = sessions.where((s) {
    final data = s.data();
    if (!data.containsKey('startTime')) return false;

    final time = (data['startTime'] as Timestamp).toDate();
    return time.isAfter(startDate);
  }).toList();

  // =========================
  // 📊 STATS
  // =========================
  Map<String, int> courseStats = {};
  Map<String, int> studentStats = {};

  for (var s in filteredSessions) {
    final data = s.data();

    String course = "Unknown";

    if (data.containsKey('course')) {
      course = data['course'];
    } else if (data.containsKey('timetableId')) {
      final tt = await firestore
          .collection("timetables")
          .doc(data['timetableId'])
          .get();

      if (tt.exists) {
        course = tt.data()?['course'] ?? "Unknown";
      }
    }

    final sessionAttendance =
        attendance.where((a) => a['sessionId'] == s.id);

    courseStats[course] =
        (courseStats[course] ?? 0) + sessionAttendance.length;

    for (var a in sessionAttendance) {
      final studentId = a['studentId'];
      studentStats[studentId] =
          (studentStats[studentId] ?? 0) + 1;
    }
  }

  final sortedStudents = studentStats.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  final totalSessions = filteredSessions.length;
  final totalAttendance = attendance.length;
  final totalStudents = students.length;

  final attendanceRate = totalStudents == 0 || totalSessions == 0
      ? 0
      : (totalAttendance / (totalStudents * totalSessions)) * 100;

  final topStudent = sortedStudents.isNotEmpty
      ? studentNames[sortedStudents.first.key] ?? "N/A"
      : "N/A";

  final lowAttendanceStudents = sortedStudents
      .where((e) => e.value < 2)
      .take(5)
      .toList();

  // =========================
  // 📄 PDF
  // =========================
  final pdf = pw.Document();

  pdf.addPage(
    pw.MultiPage(
      build: (context) => [
        // =========================
        // 🏷 HEADER
        // =========================
        pw.Container(
          padding: const pw.EdgeInsets.all(15),
          color: PdfColors.blueGrey900,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                "ATTENDANCE REPORT",
                style: pw.TextStyle(
                  color: PdfColors.white,
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                type.toUpperCase(),
                style: const pw.TextStyle(color: PdfColors.white),
              ),
            ],
          ),
        ),

        pw.SizedBox(height: 15),

        pw.Text("Lecturer: $lecturerName"),
        pw.Text("Email: $lecturerEmail"),
        pw.Text("Generated: ${DateTime.now()}"),

        pw.Divider(),

        // =========================
        // 📊 SUMMARY CARDS
        // =========================
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            _box("Students", totalStudents),
            _box("Sessions", totalSessions),
            _box("Attendance", totalAttendance),
          ],
        ),

        pw.SizedBox(height: 15),

        pw.Text(
          "Attendance Rate: ${attendanceRate.toStringAsFixed(2)}%",
          style: pw.TextStyle(
            fontSize: 14,
            fontWeight: pw.FontWeight.bold,
          ),
        ),

        pw.SizedBox(height: 20),

        // =========================
        // 🏆 TOP STUDENT
        // =========================
        pw.Container(
          padding: const pw.EdgeInsets.all(10),
          color: PdfColors.green100,
          child: pw.Text("🏆 Top Student: $topStudent"),
        ),

        pw.SizedBox(height: 20),

        // =========================
        // ⚠️ LOW ATTENDANCE
        // =========================
        pw.Text(
          "Low Attendance Warning",
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
        ),

        ...lowAttendanceStudents.map((e) {
          return pw.Text(
              studentNames[e.key] ?? "Unknown");
        }),

        pw.SizedBox(height: 20),

        // =========================
        // 📊 COURSE TABLE
        // =========================
        pw.Text("Course Breakdown",
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),

        pw.Table.fromTextArray(
          headers: ["Course", "Attendance"],
          data: courseStats.entries
              .map((e) => [e.key, e.value.toString()])
              .toList(),
        ),

        pw.SizedBox(height: 20),

        // =========================
        // 📊 BAR CHART
        // =========================
        pw.Text("Course Distribution"),

        ...courseStats.entries.map((e) {
          final maxVal = courseStats.values.isEmpty
              ? 1
              : courseStats.values.reduce((a, b) => a > b ? a : b);

          final width = (e.value / maxVal) * 300;

          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(e.key),
              pw.Container(
                height: 8,
                width: width,
                color: PdfColors.blue,
              ),
              pw.SizedBox(height: 5),
            ],
          );
        }),

        pw.SizedBox(height: 30),

        // =========================
        // ✍️ FOOTER
        // =========================
        pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text("Signed: $lecturerName"),
        ),
      ],
    ),
  );

  await Printing.layoutPdf(
    onLayout: (format) async => pdf.save(),
  );
}

// =========================
// 📦 BOX WIDGET
// =========================
static pw.Widget _box(String title, int value) {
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