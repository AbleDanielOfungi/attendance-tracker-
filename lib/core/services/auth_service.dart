// import 'package:attendance_app/data/models/user_model.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';

// class AuthService {
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   Future<UserModel?> login(String email, String password) async {
//   final result = await _auth.signInWithEmailAndPassword(
//       email: email, password: password);

//   final doc = await _firestore
//       .collection('users')
//       .doc(result.user!.uid)
//       .get();

//   if (!doc.exists) return null;

//   return UserModel.fromMap(doc.data()!, doc.id);
// }

//   Future<void> register(String email, String password, String role) async {
//     final result = await _auth.createUserWithEmailAndPassword(
//         email: email, password: password);

//     await _firestore.collection('users').doc(result.user!.uid).set({
//       'email': email,
//       'role': role,
//     });
//   }

//   Future<void> logout() async {
//     await _auth.signOut();
//   }
// }

import 'package:attendance_app/data/models/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<UserModel?> login(String email, String password) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final doc = await _firestore
          .collection('users')
          .doc(result.user!.uid)
          .get();

      if (!doc.exists) {
        throw Exception("User profile not found.");
      }

      return UserModel.fromMap(doc.data()!, doc.id);
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'invalid-credential':
        case 'wrong-password':
          throw Exception("Invalid email or password.");

        case 'user-not-found':
          throw Exception("No account found with this email.");

        case 'invalid-email':
          throw Exception("Invalid email format.");

        case 'user-disabled':
          throw Exception("This account has been disabled.");

        case 'too-many-requests':
          throw Exception("Too many login attempts. Try again later.");

        case 'network-request-failed':
          throw Exception("Check your internet connection.");

        default:
          throw Exception(e.message ?? "Login failed.");
      }
    } catch (e) {
      throw Exception("Unexpected error occurred.");
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}
