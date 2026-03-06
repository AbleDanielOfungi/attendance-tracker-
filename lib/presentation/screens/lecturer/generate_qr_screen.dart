import 'dart:async';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';

class GenerateQRScreen extends StatefulWidget {
  const GenerateQRScreen({super.key});

  @override
  State<GenerateQRScreen> createState() => _GenerateQRScreenState();
}

class _GenerateQRScreenState extends State<GenerateQRScreen> {
  String qrData = "";
  String? sessionId;
  Timer? timer;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    startSession();
  }

  /// CHECK LOCATION PERMISSION
  Future<void> checkLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception("Location permission permanently denied.");
    }
  }

  /// START LECTURE SESSION
  Future<void> startSession() async {
    try {
      await checkLocationPermission();

      Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final doc = await FirebaseFirestore.instance.collection("sessions").add({
        "lecturerId": FirebaseAuth.instance.currentUser!.uid,
        "latitude": pos.latitude,
        "longitude": pos.longitude,
        "startTime": Timestamp.now(),
        "active": true,
        "token": "",
      });

      sessionId = doc.id;

      startQRRotation();

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to start session: $e")));

      Navigator.pop(context);
    }
  }

  /// ROTATE QR EVERY 10 SECONDS
  void startQRRotation() {
    timer = Timer.periodic(const Duration(seconds: 10), (timer) async {
      if (sessionId == null) return;

      String token = const Uuid().v4().substring(0, 6);
      int timestamp = DateTime.now().millisecondsSinceEpoch;

      await FirebaseFirestore.instance
          .collection("sessions")
          .doc(sessionId)
          .update({"token": token});

      setState(() {
        qrData = "$sessionId|$timestamp|$token";
      });
    });
  }

  /// STOP SESSION WHEN SCREEN CLOSES
  @override
  void dispose() {
    timer?.cancel();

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
      appBar: AppBar(title: const Text("Live Lecture QR"), centerTitle: true),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Students scan this QR to register attendance",
              style: TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 30),

            QrImageView(data: qrData, size: 320),

            const SizedBox(height: 20),

            const Text(
              "QR refreshes every 10 seconds",
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("End Lecture Session"),
            ),
          ],
        ),
      ),
    );
  }
}
