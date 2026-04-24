import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

Future<void> exportStudentPDF(String studentId) async {
  final firestore = FirebaseFirestore.instance;

  final attendance = await firestore
      .collection("attendance")
      .where("studentId", isEqualTo: studentId)
      .get();

  final pdf = pw.Document();

  pdf.addPage(
    pw.MultiPage(
      build: (context) => [
        pw.Text("Student Attendance Report",
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),

        pw.SizedBox(height: 10),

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

  await Printing.layoutPdf(
    onLayout: (format) async => pdf.save(),
  );
}