// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';

// class SessionDetailsScreen extends StatelessWidget {
//   final String sessionId;
//   const SessionDetailsScreen({super.key, required this.sessionId});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Session Details")),
//       body: StreamBuilder<QuerySnapshot>(
//         stream: FirebaseFirestore.instance
//             .collection("attendance")
//             .where("sessionId", isEqualTo: sessionId)
//             .snapshots(),
//         builder: (context, snapshot) {
//           if (!snapshot.hasData) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           final attendanceList = snapshot.data!.docs;

//           if (attendanceList.isEmpty) {
//             return const Center(child: Text("No attendance recorded yet"));
//           }

//           return ListView.builder(
//             itemCount: attendanceList.length,
//             itemBuilder: (context, index) {
//               final att = attendanceList[index];
//               final Timestamp time = att['time'];
//               return ListTile(
//                 leading: const Icon(Icons.person),
//                 title: Text("Student ID: ${att['studentId']}"),
//                 subtitle: Text("Time: ${time.toDate()}"),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SessionDetailsScreen extends StatelessWidget {
  final String sessionId;
  const SessionDetailsScreen({super.key, required this.sessionId});

  @override
  Widget build(BuildContext context) {
    final FirebaseFirestore _firestore = FirebaseFirestore.instance;

    return Scaffold(
      appBar: AppBar(title: const Text("Session Details")),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection("attendance")
            .where("sessionId", isEqualTo: sessionId)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());

          final attendanceDocs = snapshot.data!.docs;

          if (attendanceDocs.isEmpty) {
            return const Center(child: Text("No attendance recorded yet"));
          }

          return ListView.builder(
            itemCount: attendanceDocs.length,
            itemBuilder: (context, index) {
              final record = attendanceDocs[index];
              final studentId = record['studentId'];
              final time = (record['time'] as Timestamp).toDate();

              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  leading: const Icon(Icons.person),
                  title: Text("Student ID: $studentId"),
                  subtitle: Text("Time: $time"),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
