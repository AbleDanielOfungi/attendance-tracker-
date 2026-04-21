
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AdminService {
  Future<void> createUser({
    required String email,
    required String password,
    required String role,
    required BuildContext context,
    required String adminEmail,
    required String adminPassword,
  }) async {
    User? newlyCreatedUser;

    try {
      // 1️⃣ Create user (this switches session!)
      UserCredential userCredential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      newlyCreatedUser = userCredential.user;
      String newUid = newlyCreatedUser!.uid;

      // 2️⃣ Immediately sign out the new user
      await FirebaseAuth.instance.signOut();

      // 3️⃣ Sign back in as admin
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: adminEmail,
        password: adminPassword,
      );

      // 4️⃣ NOW admin is authenticated again → safe to write Firestore
      await FirebaseFirestore.instance.collection('users').doc(newUid).set({
        'email': email,
        'role': role,
        'mustChangePassword': true,
        'createdAt': Timestamp.now(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User created successfully ✅")),
      );
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_handleAuthError(e))),
      );
    } on FirebaseException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Database error: ${e.message}")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Unexpected error: $e")),
      );
    }
  }

  String _handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return "This email is already registered.";
      case 'invalid-email':
        return "The email address is invalid.";
      case 'weak-password':
        return "Password is too weak. Use at least 6 characters.";
      case 'network-request-failed':
        return "Network error. Check your internet connection.";
      default:
        return "Authentication error: ${e.message}";
    }
  }
}