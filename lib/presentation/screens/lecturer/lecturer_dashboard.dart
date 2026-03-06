// import 'package:attendance_app/presentation/screens/active_lecture.dart';
// import 'package:attendance_app/presentation/screens/create_lecturer.dart';
// import 'package:flutter/material.dart';

// class LecturerDashboard extends StatelessWidget {
//   const LecturerDashboard({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Lecturer Dashboard")),
//       body: Column(
//         children: [
//           ElevatedButton(
//             onPressed: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                     builder: (_) => const CreateLectureScreen()),
//               );
//             },
//             child: const Text("Create Lecture"),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                     builder: (_) => const ActiveSessionsScreen()),
//               );
//             },
//             child: const Text("Start Session"),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:attendance_app/presentation/screens/lecturer/generate_qr_screen.dart';
import 'package:flutter/material.dart';

class LecturerDashboard extends StatelessWidget {
  const LecturerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Lecturer Dashboard")),
      body: Center(
        child: ElevatedButton(
          child: const Text("Start Lecture Session"),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const GenerateQRScreen()),
            );
          },
        ),
      ),
    );
  }
}
