//lecture_model.dart
class LectureModel {
  final String id;
  final String courseId;
  final double classroomLat;
  final double classroomLng;
  final DateTime startTime;
  final bool activeSession;

  LectureModel({
    required this.id,
    required this.courseId,
    required this.classroomLat,
    required this.classroomLng,
    required this.startTime,
    required this.activeSession,
  });

  factory LectureModel.fromMap(Map<String, dynamic> data, String id) {
    return LectureModel(
      id: id,
      courseId: data['courseId'],
      classroomLat: data['classroomLat'],
      classroomLng: data['classroomLng'],
      startTime: (data['startTime']).toDate(),
      activeSession: data['activeSession'],
    );
  }
}
