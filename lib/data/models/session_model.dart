//session_model.dart
class SessionModel {
  final String id;
  final String lectureId;
  final DateTime expiryTime;
  final bool active;

  SessionModel({
    required this.id,
    required this.lectureId,
    required this.expiryTime,
    required this.active,
  });

  factory SessionModel.fromMap(Map<String, dynamic> data, String id) {
    return SessionModel(
      id: id,
      lectureId: data['lectureId'],
      expiryTime: (data['expiryTime']).toDate(),
      active: data['active'],
    );
  }
}
