import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';

class ScanQRScreen extends StatelessWidget {
  const ScanQRScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Scan Attendance QR")),
      body: MobileScanner(
        onDetect: (BarcodeCapture capture) async {
          final List<Barcode> barcodes = capture.barcodes;

          for (final barcode in barcodes) {
            final String? data = barcode.rawValue;

            if (data == null) return;

            final parts = data.split("|");

            if (parts.length != 3) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text("Invalid QR Code")));
              return;
            }

            String sessionId = parts[0];
            int timestamp = int.parse(parts[1]);
            String token = parts[2];

            /// QR expiry check
            int now = DateTime.now().millisecondsSinceEpoch;

            if ((now - timestamp) > 15000) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text("QR expired")));
              return;
            }

            /// Fetch session
            final session = await FirebaseFirestore.instance
                .collection("sessions")
                .doc(sessionId)
                .get();

            final dataSession = session.data();

            if (dataSession == null || dataSession['token'] != token) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text("Invalid session")));
              return;
            }

            /// Location check
            Position studentPos = await Geolocator.getCurrentPosition();

            double distance = Geolocator.distanceBetween(
              studentPos.latitude,
              studentPos.longitude,
              dataSession['latitude'],
              dataSession['longitude'],
            );

            if (distance > 50) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("You are not in classroom")),
              );
              return;
            }

            /// Save attendance
            // await FirebaseFirestore.instance.collection("attendance").add({
            //   "studentId": FirebaseAuth.instance.currentUser!.uid,
            //   "sessionId": sessionId,
            //   "time": Timestamp.now(),
            // });

            /// BEFORE saving attendance, check if already exists
            final existing = await FirebaseFirestore.instance
                .collection("attendance")
                .where("sessionId", isEqualTo: sessionId)
                .where(
                  "studentId",
                  isEqualTo: FirebaseAuth.instance.currentUser!.uid,
                )
                .get();

            if (existing.docs.isNotEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("You already marked attendance")),
              );
              Navigator.pop(context);
              return;
            }

            /// Save attendance
            await FirebaseFirestore.instance.collection("attendance").add({
              "studentId": FirebaseAuth.instance.currentUser!.uid,
              //added new
              "studentEmail": FirebaseAuth.instance.currentUser!.email,
              "sessionId": sessionId,
              "time": Timestamp.now(),
            });

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Attendance Recorded")),
            );

            Navigator.pop(context);
          }
        },
      ),
    );
  }
}
