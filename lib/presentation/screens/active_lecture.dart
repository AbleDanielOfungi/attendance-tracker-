import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'start_session_screen.dart';

class ActiveSessionsScreen extends StatelessWidget {
  const ActiveSessionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lecturerId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: const Text("My Lectures")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('lectures')
            .where('lecturerId', isEqualTo: lecturerId)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final lectures = snapshot.data!.docs;

          if (lectures.isEmpty) {
            return const Center(
              child: Text("No lectures created"),
            );
          }

          return ListView.builder(
            itemCount: lectures.length,
            itemBuilder: (context, index) {
              final lecture = lectures[index];

              return ListTile(
                title: Text("Course: ${lecture['courseId']}"),
                subtitle: Text("Tap to start session"),
                trailing: const Icon(Icons.qr_code),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => StartSessionScreen(
                        lectureId: lecture.id,
                      ),
                    ),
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