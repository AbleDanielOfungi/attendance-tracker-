// class UserModel {
//   final String uid;
//   final String email;
//   final String role;

//   UserModel({
//     required this.uid,
//     required this.email,
//     required this.role,
//   });

//   factory UserModel.fromMap(Map<String, dynamic> data, String uid) {
//     return UserModel(
//       uid: uid,
//       email: data['email'],
//       role: data['role'],
//     );
//   }

//   Map<String, dynamic> toMap() {
//     return {
//       'email': email,
//       'role': role,
//     };
//   }
// }

class UserModel {
  final String uid;
  final String email;
  final String role;
  final bool mustChangePassword;

  UserModel({
    required this.uid,
    required this.email,
    required this.role,
    required this.mustChangePassword,
  });

  factory UserModel.fromMap(Map<String, dynamic> data, String uid) {
    return UserModel(
      uid: uid,
      email: data['email'],
      role: data['role'],
      mustChangePassword: data['mustChangePassword'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'role': role,
      'mustChangePassword': mustChangePassword,
    };
  }
}