import 'package:attendance_app/core/services/auth_service.dart';
import 'package:attendance_app/presentation/screens/admin_dashboard.dart';
import 'package:attendance_app/presentation/screens/change_password_screen.dart';
import 'package:attendance_app/presentation/screens/lecturer/lecturer_dashboard.dart';
import 'package:attendance_app/presentation/screens/student/student_dashboard.dart';
import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Student Attendance System",
              style: TextStyle(fontSize: 22),
            ),
            const SizedBox(height: 20),
            TextField(controller: emailController),
            const SizedBox(height: 10),
            TextField(controller: passwordController, obscureText: true),
            const SizedBox(height: 20),
            ElevatedButton(
              //               onPressed: () async {
              //   final user = await AuthService().login(
              //     emailController.text,
              //     passwordController.text,
              //   );

              //   if (user == null) return;

              //   if (user.mustChangePassword) {
              //     Navigator.pushReplacement(
              //       context,
              //       MaterialPageRoute(
              //         builder: (_) => ChangePasswordScreen(user: user),
              //       ),
              //     );
              //   } else {
              //     if (user.role == "admin") {
              //       Navigator.pushReplacement(
              //         context,
              //         MaterialPageRoute(builder: (_) => const AdminDashboard()),
              //       );
              //     } else if (user.role == "lecturer") {
              //       Navigator.pushReplacement(
              //         context,
              //         MaterialPageRoute(builder: (_) => const LecturerDashboard()),
              //       );
              //     } else {
              //       Navigator.pushReplacement(
              //         context,
              //         MaterialPageRoute(builder: (_) => const StudentDashboard()),
              //       );
              //     }
              //   }
              // }
              onPressed: () async {
                try {
                  final user = await AuthService().login(
                    emailController.text,
                    passwordController.text,
                  );

                  if (user == null) return;

                  if (user.mustChangePassword) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChangePasswordScreen(user: user),
                      ),
                    );
                    return;
                  }

                  if (user.role == "admin") {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const AdminDashboard()),
                    );
                  } else if (user.role == "lecturer") {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LecturerDashboard(),
                      ),
                    );
                  } else if (user.role == "student") {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const StudentDashboard(),
                      ),
                    );
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(e.toString().replaceAll("Exception: ", "")),
                    ),
                  );
                }
              },
              child: const Text("Login"),
            ),
          ],
        ),
      ),
    );
  }
}
