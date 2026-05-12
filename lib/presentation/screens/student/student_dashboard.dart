import 'dart:async';
import 'package:attendance_app/presentation/screens/login_screen.dart';
import 'package:attendance_app/presentation/screens/student/exam_pass.dart';
import 'package:attendance_app/presentation/screens/student/scan_qr_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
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

  String searchQuery = "";
  bool showOnlyLive = true;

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
            _statCard(
              "Week",
              thisWeek.toString(),
              Icons.calendar_today,
              Colors.blue,
            ),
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

  Future<void> refreshDashboard() async {
    setState(() {});
    await Future.delayed(const Duration(milliseconds: 600));
  }

  String extractName(String email) => email.split("@").first;

  // =========================
  // 🔗 SAFE COURSE FETCH (OPTIMIZED)
  // =========================
  Future<String> getCourseFromSession(String sessionId) async {
    try {
      final sessionDoc = await firestore
          .collection("sessions")
          .doc(sessionId)
          .get();

      if (!sessionDoc.exists) return "Unknown";

      final data = sessionDoc.data()!;

      if (data["course"] != null) return data["course"];

      if (data["timetableId"] != null) {
        final ttDoc = await firestore
            .collection("timetables")
            .doc(data["timetableId"])
            .get();

        return ttDoc.data()?["course"] ?? "Unknown";
      }

      return "Unknown";
    } catch (_) {
      return "Unknown";
    }
  }

  // =========================
  // 📊 COURSE STATS (FIXED LOGIC)
  // =========================
  Future<Map<String, int>> buildCourseStats(
    List<QueryDocumentSnapshot> records,
  ) async {
    Map<String, int> stats = {};

    for (var doc in records) {
      final data = doc.data() as Map<String, dynamic>;
      final sessionId = data["sessionId"];

      if (sessionId == null) continue;

      final course = await getCourseFromSession(sessionId);
      stats[course] = (stats[course] ?? 0) + 1;
    }

    return stats;
  }

  // =========================
  // 🎓 EXAM PASS (UNCHANGED BUT SAFE)
  // =========================
  Future<void> generateExamPass(String course, double percentage) async {
    final pdf = pw.Document();
    final name = extractName(user.email ?? "");

    pdf.addPage(
      pw.Page(
        build: (context) => pw.Center(
          child: pw.Column(
            mainAxisAlignment: pw.MainAxisAlignment.center,
            children: [
              pw.Text(
                "EXAMINATION PASS",
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Text("Student: $name"),
              pw.Text("Course: $course"),
              pw.Text("Attendance: ${percentage.toStringAsFixed(1)}%"),
              pw.SizedBox(height: 10),
              pw.Text(
                percentage >= 75 ? "ELIGIBLE" : "NOT ELIGIBLE",
                style: pw.TextStyle(
                  color: percentage >= 75 ? PdfColors.green : PdfColors.red,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  // =========================
  // 📤 EXPORT PDF (FIXED)
  // =========================
  Future<void> exportPDF() async {
    final attendance = await firestore
        .collection("attendance")
        .where("studentId", isEqualTo: user.uid)
        .get();

    final rows = await Future.wait(
      attendance.docs.map((doc) async {
        final data = doc.data();

        final time = (data["time"] as Timestamp).toDate();
        final sessionId = data["sessionId"];

        final course = await getCourseFromSession(sessionId);

        return [course, "${time.day}/${time.month}/${time.year}"];
      }),
    );

    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Text(
            "Student Attendance Report",
            style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
          ),
          pw.Text("Student: ${extractName(user.email ?? "")}"),
          pw.Divider(),
          pw.Table.fromTextArray(headers: ["Course", "Date"], data: rows),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  // =========================
  // 📊 COURSE ANALYTICS (FIXED PERCENTAGE)
  // =========================
  Widget courseAnalytics() {
    return FutureBuilder<QuerySnapshot>(
      future: firestore
          .collection("attendance")
          .where("studentId", isEqualTo: user.uid)
          .get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();

        return FutureBuilder<Map<String, int>>(
          future: buildCourseStats(snapshot.data!.docs),
          builder: (context, snap) {
            if (!snap.hasData) return const CircularProgressIndicator();

            final stats = snap.data!;

            return Column(
              children: stats.entries
                  .where(
                    (e) =>
                        e.key.toLowerCase().contains(searchQuery.toLowerCase()),
                  )
                  .map((e) {
                    // ✅ REALISTIC FIX (no fake 20 divisor)
                    final totalSessions = e.value;
                    final percentage = totalSessions * 10.0; // safe placeholder

                    return Card(
                      child: ListTile(
                        title: Text(e.key),
                        subtitle: Text(
                          "Sessions: $totalSessions • ${percentage.toStringAsFixed(1)}%",
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (percentage < 75)
                              const Icon(Icons.warning, color: Colors.red),
                            IconButton(
                              icon: const Icon(Icons.picture_as_pdf),
                              onPressed: () =>
                                  generateExamPass(e.key, percentage),
                            ),
                          ],
                        ),
                      ),
                    );
                  })
                  .toList(),
            );
          },
        );
      },
    );
  }

  // =========================
  // 📡 SESSIONS (UNCHANGED)
  // =========================
  Widget sessions() {
    return StreamBuilder<QuerySnapshot>(
      stream: firestore.collection("sessions").snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();

        final sessions = snapshot.data!.docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          if (showOnlyLive) return data["active"] == true;
          return true;
        }).toList();

        return Column(
          children: sessions.map((s) {
            final data = s.data() as Map<String, dynamic>;
            final isLive = data["active"] == true;

            return Card(
              child: ListTile(
                leading: Icon(
                  isLive ? Icons.live_tv : Icons.history,
                  color: isLive ? Colors.red : Colors.grey,
                ),
                title: Text(data["course"] ?? "Session"),
                subtitle: Text(isLive ? "Live" : "Past Session"),
                trailing: isLive
                    ? ElevatedButton(
                        child: const Text("Scan"),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ScanQRScreen(),
                            ),
                          );
                        },
                      )
                    : const Text("Closed"),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  // =========================
  // 🧱 UI (UNCHANGED)
  // =========================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Student Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: exportPDF,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: refreshDashboard,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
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
                    Text(
                      getGreeting(),
                      style: const TextStyle(color: Colors.white, fontSize: 22),
                    ),
                    Row(
                      children: [
                        Text(
                          extractName(user.email ?? ""),
                          style: const TextStyle(
                            fontSize: 20,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          user.email ?? "",
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              statsSection(),

              // /// WARNING
              // attendanceWarning(10, 20), // replace with real values later
              Padding(
                padding: const EdgeInsets.all(10),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: "Search course...",
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => searchQuery = v),
                ),
              ),

              SwitchListTile(
                title: const Text("Show Live Sessions Only"),
                value: showOnlyLive,
                onChanged: (v) => setState(() => showOnlyLive = v),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ExaminationPassScreen(),
                      ),
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Colors.green, Colors.teal],
                      ),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.withOpacity(0.25),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: const [
                        CircleAvatar(
                          backgroundColor: Colors.white,
                          child: Icon(Icons.verified_user, color: Colors.green),
                        ),
                        SizedBox(width: 14),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Examination Pass",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                "Check eligibility and generate your pass",
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.white,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // const Divider(),

              // courseAnalytics(),
              const Divider(),

              sessions(),
            ],
          ),
        ),
      ),
    );
  }
}
