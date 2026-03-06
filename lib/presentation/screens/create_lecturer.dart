import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class CreateLectureScreen extends StatefulWidget {
  const CreateLectureScreen({super.key});

  @override
  State<CreateLectureScreen> createState() =>
      _CreateLectureScreenState();
}

class _CreateLectureScreenState extends State<CreateLectureScreen> {
  final courseController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Lecture")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: courseController,
              decoration:
                  const InputDecoration(labelText: "Course ID"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                await FirebaseFirestore.instance
                    .collection('lectures')
                    .add({
                  'courseId': courseController.text,
                  'lecturerId':
                      FirebaseAuth.instance.currentUser!.uid,
                  'classroomLat': 0.3476,
                  'classroomLng': 32.5825,
                  'startTime': Timestamp.now(),
                  'activeSession': false,
                });
              },
              child: const Text("Save Lecture"),
            )
          ],
        ),
      ),
    );
  }
}