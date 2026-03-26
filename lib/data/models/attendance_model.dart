//attendance_model.dart
class AttendanceModel {
  final String studentId;
  final String lectureId;
  final DateTime timestamp;
  final double lat;
  final double lng;

  AttendanceModel({
    required this.studentId,
    required this.lectureId,
    required this.timestamp,
    required this.lat,
    required this.lng,
  });

  Map<String, dynamic> toMap() {
    return {
      'studentId': studentId,
      'lectureId': lectureId,
      'timestamp': timestamp,
      'lat': lat,
      'lng': lng,
    };
  }
}
