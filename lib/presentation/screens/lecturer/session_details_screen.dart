import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SessionDetailsScreen extends StatelessWidget {
  final String sessionId;

  const SessionDetailsScreen({super.key, required this.sessionId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Session Attendance")),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("attendance")
            .where("sessionId", isEqualTo: sessionId)
            .snapshots(),

        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final attendanceRecords = snapshot.data!.docs;

          if (attendanceRecords.isEmpty) {
            return const Center(child: Text("No students attended yet"));
          }

          return ListView.builder(
            itemCount: attendanceRecords.length,

            itemBuilder: (context, index) {
              final record = attendanceRecords[index];
              final studentId = record["studentId"];
              final Timestamp time = record["time"];

              return FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance
                    .collection("students")
                    .doc(studentId)
                    .get(),

                builder: (context, studentSnapshot) {
                  if (!studentSnapshot.hasData) {
                    return const ListTile(title: Text("Loading student..."));
                  }

                  final studentData =
                      studentSnapshot.data!.data() as Map<String, dynamic>;

                  return ListTile(
                    leading: const Icon(Icons.person),

                    title: Text(studentData["name"]),

                    subtitle: Text("Reg: ${studentData["registrationNumber"]}"),

                    trailing: Text(time.toDate().toString().substring(11, 16)),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
