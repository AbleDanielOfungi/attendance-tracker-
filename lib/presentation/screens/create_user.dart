import 'package:attendance_app/core/services/admin_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class CreateUserScreen extends StatefulWidget {
  const CreateUserScreen({super.key});

  @override
  State<CreateUserScreen> createState() =>
      _CreateUserScreenState();
}

class _CreateUserScreenState extends State<CreateUserScreen> {
  final emailController = TextEditingController();
  String role = "student";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create User")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: emailController,
              decoration:
                  const InputDecoration(labelText: "Email"),
            ),
            DropdownButton<String>(
              value: role,
              items: const [
                DropdownMenuItem(
                    value: "student", child: Text("Student")),
                DropdownMenuItem(
                    value: "lecturer", child: Text("Lecturer")),
              ],
              onChanged: (value) {
                setState(() {
                  role = value!;
                });
              },
            ),
            const SizedBox(height: 20),
            // ElevatedButton(
            //   onPressed: () async {
            //     await FirebaseAuth.instance
            //         .createUserWithEmailAndPassword(
            //       email: emailController.text,
            //       password: "Default@123",
            //     );

            //     final uid = FirebaseAuth
            //         .instance.currentUser!.uid;

            //     await FirebaseFirestore.instance
            //         .collection('users')
            //         .doc(uid)
            //         .set({
            //       'email': emailController.text,
            //       'role': role,
            //       'mustChangePassword': true,
            //       'createdAt': Timestamp.now(),
            //     });

            //     ScaffoldMessenger.of(context).showSnackBar(
            //         const SnackBar(
            //             content: Text("User Created")));
            //   },
            //   child: const Text("Create"),
            // )

            ElevatedButton(
  onPressed: () async {
    final adminEmail = "admin@school.com"; // default admin email
    final adminPassword = "Admin1234"; // default/admin password
    await AdminService().createUser(
      email: emailController.text,
      password: "Default@123",
      role: role,
      context: context,
      adminEmail: adminEmail,
      adminPassword: adminPassword,
    );
  },
  child: const Text("Create"),
),
          ],
        ),
      ),
    );
  }
}

