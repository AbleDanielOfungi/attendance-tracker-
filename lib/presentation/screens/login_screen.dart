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

//   bool _obscurePassword = true;
//   bool _isLoading = false;

//   String? errorMessage;

//   /// =========================
//   /// 🔐 LOGIN HANDLER
//   /// =========================
//   Future<void> login() async {
//     setState(() {
//       _isLoading = true;
//       errorMessage = null;
//     });

//     try {
//       final user = await AuthService().login(
//         emailController.text.trim(),
//         passwordController.text.trim(),
//       );

//       if (!mounted) return;

//       if (user == null) {
//         setState(() {
//           errorMessage = "Invalid email or password";
//         });
//         return;
//       }

//       /// 🔁 FORCE PASSWORD CHANGE
//       if (user.mustChangePassword) {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (_) => ChangePasswordScreen(user: user)),
//         );
//         return;
//       }

//       /// 🧭 ROLE ROUTING
//       Widget target;

//       switch (user.role) {
//         case "admin":
//           target = const AdminDashboard();
//           break;
//         case "lecturer":
//           target = const LecturerDashboard();
//           break;
//         default:
//           target = const StudentDashboard();
//       }

//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(builder: (_) => target),
//       );
//     } catch (e) {
//       if (!mounted) return;

//       setState(() {
//         errorMessage = e.toString().replaceAll("Exception: ", "");
//       });

//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text(errorMessage!)));
//     } finally {
//       if (mounted) {
//         setState(() => _isLoading = false);
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             colors: [Colors.indigo, Colors.blue],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//         ),
//         child: Center(
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.all(20),
//             child: Card(
//               elevation: 10,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Padding(
//                 padding: const EdgeInsets.all(20),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     const Icon(Icons.lock, size: 60, color: Colors.indigo),

//                     const SizedBox(height: 10),

//                     const Text(
//                       "Student Attendance System",
//                       textAlign: TextAlign.center,
//                       style: TextStyle(
//                         fontSize: 22,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),

//                     const SizedBox(height: 20),

//                     /// =========================
//                     /// 📧 EMAIL
//                     /// =========================
//                     TextField(
//                       controller: emailController,
//                       keyboardType: TextInputType.emailAddress,
//                       decoration: const InputDecoration(
//                         labelText: "Email",
//                         prefixIcon: Icon(Icons.email),
//                         border: OutlineInputBorder(),
//                       ),
//                     ),

//                     const SizedBox(height: 15),

//                     /// =========================
//                     /// 🔑 PASSWORD
//                     /// =========================
//                     TextField(
//                       controller: passwordController,
//                       obscureText: _obscurePassword,
//                       decoration: InputDecoration(
//                         labelText: "Password",
//                         prefixIcon: const Icon(Icons.lock),
//                         border: const OutlineInputBorder(),
//                         suffixIcon: IconButton(
//                           icon: Icon(
//                             _obscurePassword
//                                 ? Icons.visibility_off
//                                 : Icons.visibility,
//                           ),
//                           onPressed: () {
//                             setState(() {
//                               _obscurePassword = !_obscurePassword;
//                             });
//                           },
//                         ),
//                       ),
//                     ),

//                     const SizedBox(height: 10),

//                     /// =========================
//                     /// ⚠️ ERROR MESSAGE
//                     /// =========================
//                     if (errorMessage != null)
//                       Text(
//                         errorMessage!,
//                         style: const TextStyle(
//                           color: Colors.red,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),

//                     const SizedBox(height: 20),

//                     /// =========================
//                     /// 🔘 LOGIN BUTTON
//                     /// =========================
//                     SizedBox(
//                       width: double.infinity,
//                       height: 50,
//                       child: ElevatedButton(
//                         onPressed: _isLoading ? null : login,
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.indigo,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                         ),
//                         child: _isLoading
//                             ? const SizedBox(
//                                 height: 20,
//                                 width: 20,
//                                 child: CircularProgressIndicator(
//                                   color: Colors.white,
//                                   strokeWidth: 2,
//                                 ),
//                               )
//                             : const Text(
//                                 "Login",
//                                 style: TextStyle(
//                                   fontSize: 18,
//                                   color: Colors.white,
//                                 ),
//                               ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
