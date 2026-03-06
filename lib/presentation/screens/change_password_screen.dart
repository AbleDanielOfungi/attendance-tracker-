// import 'package:attendance_app/data/models/user_model.dart';
// import 'package:attendance_app/presentation/screens/admin_dashboard.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';

// class ChangePasswordScreen extends StatefulWidget {
//   final UserModel user;

//   const ChangePasswordScreen({super.key, required this.user});

//   @override
//   State<ChangePasswordScreen> createState() =>
//       _ChangePasswordScreenState();
// }

// class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
//   final newPasswordController = TextEditingController();

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Change Password")),
//       body: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           children: [
//             const Text("You must change your default password"),
//             const SizedBox(height: 20),
//             TextField(
//               controller: newPasswordController,
//               obscureText: true,
//               decoration: const InputDecoration(
//                   labelText: "New Password"),
//             ),
//             const SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: () async {
//                 await FirebaseAuth.instance.currentUser!
//                     .updatePassword(newPasswordController.text);

//                 await FirebaseFirestore.instance
//                     .collection('users')
//                     .doc(widget.user.uid)
//                     .update({
//                   'mustChangePassword': false
//                 });

//                 Navigator.pushReplacement(
//                   context,
//                   MaterialPageRoute(
//                       builder: (_) => const AdminDashboard()),
//                 );
//               },
//               child: const Text("Update Password"),
//             )
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:attendance_app/data/models/user_model.dart';
import 'package:attendance_app/presentation/screens/admin_dashboard.dart';
import 'package:attendance_app/presentation/screens/student/student_dashboard.dart';
import 'package:attendance_app/presentation/screens/lecturer/lecturer_dashboard.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ChangePasswordScreen extends StatefulWidget {
  final UserModel user;

  const ChangePasswordScreen({super.key, required this.user});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final newPasswordController = TextEditingController();
  bool isLoading = false;

  Future<void> _updatePassword() async {
    try {
      setState(() => isLoading = true);

      final currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser == null) {
        throw Exception("User not logged in");
      }

      // 1️⃣ Update password in Firebase Auth
      await currentUser.updatePassword(newPasswordController.text.trim());

      // 2️⃣ Update mustChangePassword in Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .update({'mustChangePassword': false});

      // 3️⃣ Navigate based on role
      Widget destination;

      switch (widget.user.role) {
        case "admin":
          destination = const AdminDashboard();
          break;
        case "lecturer":
          destination = const LecturerDashboard();
          break;
        case "student":
          destination = const StudentDashboard();
          break;
        default:
          throw Exception("Unknown role");
      }

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => destination),
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? "Password update failed")),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Something went wrong")));
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Change Password")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text("You must change your default password"),
            const SizedBox(height: 20),
            TextField(
              controller: newPasswordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: "New Password"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: isLoading ? null : _updatePassword,
              child: isLoading
                  ? const CircularProgressIndicator()
                  : const Text("Update Password"),
            ),
          ],
        ),
      ),
    );
  }
}
