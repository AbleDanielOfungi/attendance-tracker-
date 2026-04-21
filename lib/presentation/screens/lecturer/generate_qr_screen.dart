// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:qr_flutter/qr_flutter.dart';
// import 'package:uuid/uuid.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:geolocator/geolocator.dart';

// class GenerateQRScreen extends StatefulWidget {
//   final DateTime startTime;

//   const GenerateQRScreen({super.key, required this.startTime});

//   @override
//   State<GenerateQRScreen> createState() => _GenerateQRScreenState();
// }

// class _GenerateQRScreenState extends State<GenerateQRScreen> {
//   String qrData = "";
//   String? sessionId;
//   Timer? timer;
//   bool isLoading = true;
//   bool isEnding = false;

//   @override
//   void initState() {
//     super.initState();
//     startSession();
//   }

//   /// 🚀 START SESSION
//   Future<void> startSession() async {
//     try {
//       /// Ensure location permission
//       Position pos = await Geolocator.getCurrentPosition();

//       final now = DateTime.now();

//       /// If no valid startTime passed → fallback to NOW
//       final startTime = widget.startTime.isBefore(now) ? now : widget.startTime;

//       final doc = await FirebaseFirestore.instance.collection("sessions").add({
//         "lecturerId": FirebaseAuth.instance.currentUser!.uid,
//         "latitude": pos.latitude,
//         "longitude": pos.longitude,
//         "startTime": Timestamp.fromDate(startTime),
//         "active": true,
//         "token": "",
//         "notifyStudents": true, // 🔥 triggers student notifications
//         "createdAt": Timestamp.now(),
//       });

//       sessionId = doc.id;

//       startQRRotation();

//       setState(() => isLoading = false);
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text("Failed to start session: $e")));
//       Navigator.pop(context);
//     }
//   }

//   /// 🔁 ROTATE QR EVERY 10s
//   void startQRRotation() {
//     timer?.cancel();

//     timer = Timer.periodic(const Duration(seconds: 10), (timer) async {
//       if (sessionId == null) return;

//       final token = const Uuid().v4().substring(0, 6);
//       final timestamp = DateTime.now().millisecondsSinceEpoch;

//       await FirebaseFirestore.instance
//           .collection("sessions")
//           .doc(sessionId)
//           .update({"token": token});

//       if (mounted) {
//         setState(() {
//           qrData = "$sessionId|$timestamp|$token";
//         });
//       }
//     });
//   }

//   /// 🛑 END SESSION (IMPORTANT)
//   Future<void> endSession() async {
//     if (sessionId == null) return;

//     setState(() => isEnding = true);

//     try {
//       await FirebaseFirestore.instance
//           .collection("sessions")
//           .doc(sessionId)
//           .update({"active": false});

//       timer?.cancel();

//       if (mounted) Navigator.pop(context);
//     } catch (e) {
//       setState(() => isEnding = false);

//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text("Failed to end session: $e")));
//     }
//   }

//   @override
//   void dispose() {
//     timer?.cancel();

//     /// Safety: mark inactive if screen closed
//     if (sessionId != null) {
//       FirebaseFirestore.instance.collection("sessions").doc(sessionId).update({
//         "active": false,
//       });
//     }

//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (isLoading) {
//       return const Scaffold(body: Center(child: CircularProgressIndicator()));
//     }

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Live QR Session"),
//         actions: [
//           TextButton(
//             onPressed: isEnding ? null : endSession,
//             child: isEnding
//                 ? const SizedBox(
//                     height: 18,
//                     width: 18,
//                     child: CircularProgressIndicator(strokeWidth: 2),
//                   )
//                 : const Text("End", style: TextStyle(color: Colors.white)),
//           ),
//         ],
//       ),
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             if (qrData.isNotEmpty)
//               QrImageView(data: qrData, size: 280)
//             else
//               const CircularProgressIndicator(),

//             const SizedBox(height: 20),

//             const Text(
//               "QR refreshes every 10 seconds",
//               style: TextStyle(color: Colors.grey),
//             ),

//             const SizedBox(height: 10),

//             Text(
//               "Session ID: ${sessionId?.substring(0, 6) ?? ''}",
//               style: const TextStyle(fontWeight: FontWeight.bold),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';

class GenerateQRScreen extends StatefulWidget {
  final DateTime startTime;
  final String course; // ✅ NEW
  final String room; // ✅ NEW

  const GenerateQRScreen({
    super.key,
    required this.startTime,
    required this.course,
    required this.room,
  });

  @override
  State<GenerateQRScreen> createState() => _GenerateQRScreenState();
}

class _GenerateQRScreenState extends State<GenerateQRScreen> {
  String qrData = "";
  String? sessionId;
  Timer? timer;
  bool isLoading = true;
  bool isEnding = false;

  @override
  void initState() {
    super.initState();
    startSession();
  }

  /// 🚀 START SESSION
  Future<void> startSession() async {
    try {
      /// 📍 Get lecturer location
      Position pos = await Geolocator.getCurrentPosition();

      final now = DateTime.now();

      /// Ensure start time is not in past
      final startTime = widget.startTime.isBefore(now) ? now : widget.startTime;

      /// 📝 CREATE SESSION IN FIRESTORE
      final doc = await FirebaseFirestore.instance.collection("sessions").add({
        "lecturerId": FirebaseAuth.instance.currentUser!.uid,
        "latitude": pos.latitude,
        "longitude": pos.longitude,
        "startTime": Timestamp.fromDate(startTime),
        "active": true,
        "token": "",
        "notifyStudents": true, // 🔥 used for notifications
        "course": widget.course, // ✅ NEW
        "room": widget.room, // ✅ NEW
        "createdAt": Timestamp.now(),
      });

      sessionId = doc.id;

      startQRRotation();

      setState(() => isLoading = false);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to start session: $e")));
      Navigator.pop(context);
    }
  }

  /// 🔁 QR ROTATION
  void startQRRotation() {
    timer?.cancel();

    timer = Timer.periodic(const Duration(seconds: 10), (timer) async {
      if (sessionId == null) return;

      final token = const Uuid().v4().substring(0, 6);
      final timestamp = DateTime.now().millisecondsSinceEpoch;

      await FirebaseFirestore.instance
          .collection("sessions")
          .doc(sessionId)
          .update({"token": token});

      if (mounted) {
        setState(() {
          qrData = "$sessionId|$timestamp|$token";
        });
      }
    });
  }

  /// 🛑 END SESSION
  Future<void> endSession() async {
    if (sessionId == null) return;

    setState(() => isEnding = true);

    try {
      await FirebaseFirestore.instance
          .collection("sessions")
          .doc(sessionId)
          .update({"active": false});

      timer?.cancel();

      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => isEnding = false);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to end session: $e")));
    }
  }

  @override
  void dispose() {
    timer?.cancel();

    /// Safety fallback
    if (sessionId != null) {
      FirebaseFirestore.instance.collection("sessions").doc(sessionId).update({
        "active": false,
      });
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Live QR Session"),
        actions: [
          TextButton(
            onPressed: isEnding ? null : endSession,
            child: isEnding
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text("End", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            /// 📌 COURSE INFO
            Text(
              widget.course,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(
              "Room: ${widget.room}",
              style: const TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 20),

            /// 🔳 QR
            if (qrData.isNotEmpty)
              QrImageView(data: qrData, size: 280)
            else
              const CircularProgressIndicator(),

            const SizedBox(height: 20),

            const Text(
              "QR refreshes every 10 seconds",
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 10),

            Text(
              "Session ID: ${sessionId?.substring(0, 6) ?? ''}",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
