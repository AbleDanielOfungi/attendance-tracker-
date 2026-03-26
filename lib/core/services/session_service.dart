//session_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';

class SessionService {
  final _firestore = FirebaseFirestore.instance;

  /// LECTURER: Start Session
  Future<String> startSession(String lectureId) async {
    final doc = _firestore.collection('sessions').doc();

    await doc.set({
      'lectureId': lectureId,
      'expiryTime': Timestamp.fromDate(
        DateTime.now().add(const Duration(minutes: 5)),
      ),
      'active': true,
    });

    return doc.id; // This is what goes inside QR
  }

  /// STUDENT: Validate & Mark Attendance
  Future<void> validateAndMarkAttendance(String sessionId) async {
    final sessionDoc = await _firestore
        .collection('sessions')
        .doc(sessionId)
        .get();

    if (!sessionDoc.exists) {
      throw Exception("Invalid session");
    }

    final expiry = (sessionDoc['expiryTime'] as Timestamp).toDate();

    if (DateTime.now().isAfter(expiry)) {
      throw Exception("Session expired");
    }

    final lectureId = sessionDoc['lectureId'];

    final lectureDoc = await _firestore
        .collection('lectures')
        .doc(lectureId)
        .get();

    final classroomLat = lectureDoc['classroomLat'];
    final classroomLng = lectureDoc['classroomLng'];

    final position = await Geolocator.getCurrentPosition();

    double distance = Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      classroomLat,
      classroomLng,
    );

    if (distance > 30) {
      throw Exception("You are not inside classroom");
    }

    // Prevent double marking
    final existing = await _firestore
        .collection('attendance')
        .where('studentId', isEqualTo: FirebaseAuth.instance.currentUser!.uid)
        .where('lectureId', isEqualTo: lectureId)
        .get();

    if (existing.docs.isNotEmpty) {
      throw Exception("Already marked attendance");
    }

    await _firestore.collection('attendance').add({
      'studentId': FirebaseAuth.instance.currentUser!.uid,
      'lectureId': lectureId,
      'timestamp': Timestamp.now(),
      'lat': position.latitude,
      'lng': position.longitude,
    });
  }
}
