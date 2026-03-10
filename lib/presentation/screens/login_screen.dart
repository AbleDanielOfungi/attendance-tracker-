// import 'package:attendance_app/core/services/auth_service.dart';
// import 'package:attendance_app/presentation/screens/admin_dashboard.dart';
// import 'package:attendance_app/presentation/screens/change_password_screen.dart';
// import 'package:attendance_app/presentation/screens/lecturer/lecturer_dashboard.dart';
// import 'package:attendance_app/presentation/screens/student/student_dashboard.dart';
// import 'package:flutter/material.dart';

// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});

//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen> {
//   final emailController = TextEditingController();
//   final passwordController = TextEditingController();

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const Text(
//               "Student Attendance System",
//               style: TextStyle(fontSize: 22),
//             ),
//             const SizedBox(height: 20),
//             TextField(controller: emailController),
//             const SizedBox(height: 10),
//             TextField(controller: passwordController, obscureText: true),
//             const SizedBox(height: 20),
//             ElevatedButton(

//               onPressed: () async {
//                 try {
//                   final user = await AuthService().login(
//                     emailController.text,
//                     passwordController.text,
//                   );

//                   if (user == null) return;

//                   if (user.mustChangePassword) {
//                     Navigator.pushReplacement(
//                       context,
//                       MaterialPageRoute(
//                         builder: (_) => ChangePasswordScreen(user: user),
//                       ),
//                     );
//                     return;
//                   }

//                   if (user.role == "admin") {
//                     Navigator.pushReplacement(
//                       context,
//                       MaterialPageRoute(builder: (_) => const AdminDashboard()),
//                     );
//                   } else if (user.role == "lecturer") {
//                     Navigator.pushReplacement(
//                       context,
//                       MaterialPageRoute(
//                         builder: (_) => const LecturerDashboard(),
//                       ),
//                     );
//                   } else if (user.role == "student") {
//                     Navigator.pushReplacement(
//                       context,
//                       MaterialPageRoute(
//                         builder: (_) => const StudentDashboard(),
//                       ),
//                     );
//                   }
//                 } catch (e) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(
//                       content: Text(e.toString().replaceAll("Exception: ", "")),
//                     ),
//                   );
//                 }
//               },
//               child: const Text("Login"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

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
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "Student Attendance System",
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 40),

              /// Email TextField
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: "Email",
                  hintText: "Enter your email",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
              ),
              const SizedBox(height: 20),

              /// Password TextField with toggle
              TextField(
                controller: passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: "Password",
                  hintText: "Enter your password",
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 30),

              /// Login Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {
                    try {
                      final user = await AuthService().login(
                        emailController.text,
                        passwordController.text,
                      );

                      if (user == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Invalid credentials")),
                        );
                        return;
                      }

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
                          MaterialPageRoute(
                            builder: (_) => const AdminDashboard(),
                          ),
                        );
                      } else if (user.role == "lecturer") {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LecturerDashboard(),
                          ),
                        );
                      } else {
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
                          content: Text(
                            e.toString().replaceAll("Exception: ", ""),
                          ),
                        ),
                      );
                    }
                  },
                  child: const Text("Login", style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
