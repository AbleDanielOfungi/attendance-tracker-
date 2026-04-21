// import 'package:flutter/material.dart';
// import 'package:mobile_scanner/mobile_scanner.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:geolocator/geolocator.dart';

// class ScanQRScreen extends StatelessWidget {
//   const ScanQRScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Scan Attendance QR")),
//       body: MobileScanner(
//         onDetect: (BarcodeCapture capture) async {
//           final List<Barcode> barcodes = capture.barcodes;

//           for (final barcode in barcodes) {
//             final String? data = barcode.rawValue;

//             if (data == null) return;

//             final parts = data.split("|");

//             if (parts.length != 3) {
//               ScaffoldMessenger.of(
//                 context,
//               ).showSnackBar(const SnackBar(content: Text("Invalid QR Code")));
//               return;
//             }

//             String sessionId = parts[0];
//             int timestamp = int.parse(parts[1]);
//             String token = parts[2];

//             /// QR expiry check
//             int now = DateTime.now().millisecondsSinceEpoch;

//             if ((now - timestamp) > 15000) {
//               ScaffoldMessenger.of(
//                 context,
//               ).showSnackBar(const SnackBar(content: Text("QR expired")));
//               return;
//             }

//             /// Fetch session
//             final session = await FirebaseFirestore.instance
//                 .collection("sessions")
//                 .doc(sessionId)
//                 .get();

//             final dataSession = session.data();

//             if (dataSession == null || dataSession['token'] != token) {
//               ScaffoldMessenger.of(
//                 context,
//               ).showSnackBar(const SnackBar(content: Text("Invalid session")));
//               return;
//             }

//             /// Location check
//             Position studentPos = await Geolocator.getCurrentPosition();

//             double distance = Geolocator.distanceBetween(
//               studentPos.latitude,
//               studentPos.longitude,
//               dataSession['latitude'],
//               dataSession['longitude'],
//             );

//             if (distance > 50) {
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(content: Text("You are not in classroom")),
//               );
//               return;
//             }

//             /// Save attendance
//             // await FirebaseFirestore.instance.collection("attendance").add({
//             //   "studentId": FirebaseAuth.instance.currentUser!.uid,
//             //   "sessionId": sessionId,
//             //   "time": Timestamp.now(),
//             // });

//             /// BEFORE saving attendance, check if already exists
//             final existing = await FirebaseFirestore.instance
//                 .collection("attendance")
//                 .where("sessionId", isEqualTo: sessionId)
//                 .where(
//                   "studentId",
//                   isEqualTo: FirebaseAuth.instance.currentUser!.uid,
//                 )
//                 .get();

//             if (existing.docs.isNotEmpty) {
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(content: Text("You already marked attendance")),
//               );
//               Navigator.pop(context);
//               return;
//             }

//             /// Save attendance
//             await FirebaseFirestore.instance.collection("attendance").add({
//               "studentId": FirebaseAuth.instance.currentUser!.uid,
//               //added new
//               "studentEmail": FirebaseAuth.instance.currentUser!.email,
//               "sessionId": sessionId,
//               "time": Timestamp.now(),
//             });

//             ScaffoldMessenger.of(context).showSnackBar(
//               const SnackBar(content: Text("Attendance Recorded")),
//             );

//             Navigator.pop(context);
//           }
//         },
//       ),
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:mobile_scanner/mobile_scanner.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:geolocator/geolocator.dart';

// class ScanQRScreen extends StatelessWidget {
//   const ScanQRScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Scan Attendance QR")),
//       body: MobileScanner(
//         onDetect: (BarcodeCapture capture) async {
//           final barcodes = capture.barcodes;

//           for (final barcode in barcodes) {
//             final String? data = barcode.rawValue;

//             if (data == null) return;

//             final parts = data.split("|");

//             if (parts.length != 3) {
//               ScaffoldMessenger.of(
//                 context,
//               ).showSnackBar(const SnackBar(content: Text("Invalid QR Code")));
//               return;
//             }

//             String sessionId = parts[0];
//             int timestamp = int.parse(parts[1]);
//             String token = parts[2];

//             /// ✅ QR expiry check
//             int now = DateTime.now().millisecondsSinceEpoch;
//             if ((now - timestamp) > 15000) {
//               ScaffoldMessenger.of(
//                 context,
//               ).showSnackBar(const SnackBar(content: Text("QR expired")));
//               return;
//             }

//             /// ✅ Fetch session
//             final sessionDoc = await FirebaseFirestore.instance
//                 .collection("sessions")
//                 .doc(sessionId)
//                 .get();

//             final dataSession = sessionDoc.data();

//             if (dataSession == null || dataSession['token'] != token) {
//               ScaffoldMessenger.of(
//                 context,
//               ).showSnackBar(const SnackBar(content: Text("Invalid session")));
//               return;
//             }

//             /// ✅ Check if session is still active
//             if (dataSession['active'] == false) {
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(content: Text("Session has ended")),
//               );
//               return;
//             }

//             /// ✅ Location check
//             Position studentPos = await Geolocator.getCurrentPosition();

//             double distance = Geolocator.distanceBetween(
//               studentPos.latitude,
//               studentPos.longitude,
//               dataSession['latitude'],
//               dataSession['longitude'],
//             );

//             if (distance > 50) {
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(content: Text("You are not in classroom")),
//               );
//               return;
//             }

//             /// 🔥 NEW: UNIQUE ATTENDANCE ID
//             final student = FirebaseAuth.instance.currentUser!;
//             final studentId = student.uid;
//             final attendanceId = "${sessionId}_$studentId";

//             final attendanceRef = FirebaseFirestore.instance
//                 .collection("attendance")
//                 .doc(attendanceId);

//             final existing = await attendanceRef.get();

//             /// ✅ Prevent duplicate
//             if (existing.exists) {
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(content: Text("Attendance already recorded")),
//               );
//               Navigator.pop(context);
//               return;
//             }

//             /// ✅ Save attendance
//             await attendanceRef.set({
//               "studentId": studentId,
//               "studentEmail": student.email,
//               "sessionId": sessionId,
//               "time": Timestamp.now(),
//             });

//             ScaffoldMessenger.of(context).showSnackBar(
//               const SnackBar(content: Text("Attendance Recorded")),
//             );

//             Navigator.pop(context);
//           }
//         },
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';

class ScanQRScreen extends StatefulWidget {
  const ScanQRScreen({super.key});

  @override
  State<ScanQRScreen> createState() => _ScanQRScreenState();
}

class _ScanQRScreenState extends State<ScanQRScreen> {
  bool isProcessing = false;

  Future<void> handleScan(String data) async {
    if (isProcessing) return;
    isProcessing = true;

    try {
      final parts = data.split("|");

      if (parts.length != 3) {
        throw "Invalid QR Code";
      }

      final sessionId = parts[0];
      final timestamp = int.tryParse(parts[1]);
      final token = parts[2];

      if (timestamp == null) throw "Invalid QR";

      /// 🔥 EXPIRY CHECK (15 seconds)
      final now = DateTime.now().millisecondsSinceEpoch;
      if ((now - timestamp) > 15000) {
        throw "QR Expired";
      }

      /// 🔥 FETCH SESSION
      final sessionDoc = await FirebaseFirestore.instance
          .collection("sessions")
          .doc(sessionId)
          .get();

      final sessionData = sessionDoc.data();

      if (sessionData == null) throw "Session not found";

      /// 🔐 TOKEN VALIDATION
      if (sessionData['token'] != token) {
        throw "Invalid QR (token mismatch)";
      }

      /// ❌ SESSION NOT ACTIVE
      if (sessionData['active'] != true) {
        throw "Session is not active";
      }

      /// 📍 LOCATION CHECK
      Position pos = await Geolocator.getCurrentPosition();

      final distance = Geolocator.distanceBetween(
        pos.latitude,
        pos.longitude,
        sessionData['latitude'],
        sessionData['longitude'],
      );

      if (distance > 50) {
        throw "You are not in classroom";
      }

      final user = FirebaseAuth.instance.currentUser!;

      /// 🔁 CHECK DUPLICATE ATTENDANCE
      final existing = await FirebaseFirestore.instance
          .collection("attendance")
          .where("sessionId", isEqualTo: sessionId)
          .where("studentId", isEqualTo: user.uid)
          .get();

      if (existing.docs.isNotEmpty) {
        throw "You already marked attendance";
      }

      /// ✅ SAVE ATTENDANCE
      await FirebaseFirestore.instance.collection("attendance").add({
        "studentId": user.uid,
        "studentEmail": user.email,
        "sessionId": sessionId,
        "time": Timestamp.now(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Attendance Recorded")),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }

    await Future.delayed(const Duration(seconds: 2));
    isProcessing = false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Scan Attendance QR")),
      body: Stack(
        children: [
          MobileScanner(
            onDetect: (capture) {
              final barcodes = capture.barcodes;

              for (final barcode in barcodes) {
                final raw = barcode.rawValue;
                if (raw != null) {
                  handleScan(raw);
                  break;
                }
              }
            },
          ),

          /// 🔥 SCAN OVERLAY UI
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 3),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          /// 🔥 LOADING OVERLAY
          if (isProcessing)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}