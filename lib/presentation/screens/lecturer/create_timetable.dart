// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';

// class CreateTimetableScreen extends StatefulWidget {
//   const CreateTimetableScreen({super.key});

//   @override
//   State<CreateTimetableScreen> createState() => _CreateTimetableScreenState();
// }

// class _CreateTimetableScreenState extends State<CreateTimetableScreen> {
//   final courseCtrl = TextEditingController();
//   final roomCtrl = TextEditingController();

//   String selectedDay = "Monday";
//   TimeOfDay? startTime;
//   TimeOfDay? endTime;

//   final days = [
//     "Monday",
//     "Tuesday",
//     "Wednesday",
//     "Thursday",
//     "Friday",
//   ];

//   Future<void> pickTime(bool isStart) async {
//     final time = await showTimePicker(
//       context: context,
//       initialTime: TimeOfDay.now(),
//     );

//     if (time != null) {
//       setState(() {
//         if (isStart) {
//           startTime = time;
//         } else {
//           endTime = time;
//         }
//       });
//     }
//   }

//   Future<void> saveTimetable() async {
//     final user = FirebaseAuth.instance.currentUser!;

//     if (courseCtrl.text.isEmpty ||
//         roomCtrl.text.isEmpty ||
//         startTime == null ||
//         endTime == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Fill all fields")),
//       );
//       return;
//     }

//     await FirebaseFirestore.instance.collection("timetables").add({
//       "lecturerId": user.uid,
//       "course": courseCtrl.text,
//       "room": roomCtrl.text,
//       "day": selectedDay,
//       "startTime":
//           "${startTime!.hour.toString().padLeft(2, '0')}:${startTime!.minute.toString().padLeft(2, '0')}",
//       "endTime":
//           "${endTime!.hour.toString().padLeft(2, '0')}:${endTime!.minute.toString().padLeft(2, '0')}",
//       "createdAt": Timestamp.now(),
//     });

//     Navigator.pop(context);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Create Timetable")),

//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             TextField(
//               controller: courseCtrl,
//               decoration: const InputDecoration(labelText: "Course"),
//             ),

//             TextField(
//               controller: roomCtrl,
//               decoration: const InputDecoration(labelText: "Room"),
//             ),

//             const SizedBox(height: 10),

//             DropdownButtonFormField(
//               value: selectedDay,
//               items: days
//                   .map((d) => DropdownMenuItem(value: d, child: Text(d)))
//                   .toList(),
//               onChanged: (v) {
//                 setState(() {
//                   selectedDay = v!;
//                 });
//               },
//               decoration: const InputDecoration(labelText: "Day"),
//             ),

//             const SizedBox(height: 10),

//             Row(
//               children: [
//                 Expanded(
//                   child: ElevatedButton(
//                     onPressed: () => pickTime(true),
//                     child: Text(startTime == null
//                         ? "Start Time"
//                         : startTime!.format(context)),
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: ElevatedButton(
//                     onPressed: () => pickTime(false),
//                     child: Text(endTime == null
//                         ? "End Time"
//                         : endTime!.format(context)),
//                   ),
//                 ),
//               ],
//             ),

//             const SizedBox(height: 20),

//             ElevatedButton(
//               onPressed: saveTimetable,
//               child: const Text("Save Timetable"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// import 'package:attendance_app/core/services/timetable_service.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';

// class CreateTimetableScreen extends StatefulWidget {
//   const CreateTimetableScreen({super.key});

//   @override
//   State<CreateTimetableScreen> createState() => _CreateTimetableScreenState();
// }

// class _CreateTimetableScreenState extends State<CreateTimetableScreen> {
//   final courseCtrl = TextEditingController();
//   final roomCtrl = TextEditingController();

//   String selectedDay = "Monday";
//   TimeOfDay? startTime;
//   TimeOfDay? endTime;

//   /// 🔥 NOW INCLUDES WEEKENDS
//   final days = [
//     "Monday",
//     "Tuesday",
//     "Wednesday",
//     "Thursday",
//     "Friday",
//     "Saturday",
//     "Sunday"
//   ];

//   Future<void> pickTime(bool isStart) async {
//     final time = await showTimePicker(
//       context: context,
//       initialTime: TimeOfDay.now(),
//     );

//     if (time != null) {
//       setState(() {
//         if (isStart) {
//           startTime = time;
//         } else {
//           endTime = time;
//         }
//       });
//     }
//   }

//   /// 🔥 CONVERT TIME PROPERLY
//   DateTime _convertToDateTime(TimeOfDay time, String day) {
//     final now = DateTime.now();

//     final daysMap = {
//       "Monday": DateTime.monday,
//       "Tuesday": DateTime.tuesday,
//       "Wednesday": DateTime.wednesday,
//       "Thursday": DateTime.thursday,
//       "Friday": DateTime.friday,
//       "Saturday": DateTime.saturday,
//       "Sunday": DateTime.sunday,
//     };

//     DateTime date = DateTime(
//       now.year,
//       now.month,
//       now.day,
//       time.hour,
//       time.minute,
//     );

//     while (date.weekday != daysMap[day]) {
//       date = date.add(const Duration(days: 1));
//     }

//     return date;
//   }

//   Future<void> saveTimetable() async {
//     final user = FirebaseAuth.instance.currentUser!;

//     if (courseCtrl.text.isEmpty ||
//         roomCtrl.text.isEmpty ||
//         startTime == null ||
//         endTime == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Fill all fields")),
//       );
//       return;
//     }

//     try {
//       /// 1️⃣ SAVE TO FIRESTORE
//       final docRef =
//           await FirebaseFirestore.instance.collection("timetables").add({
//         "lecturerId": user.uid,
//         "course": courseCtrl.text,
//         "room": roomCtrl.text,
//         "day": selectedDay,
//         "startTime":
//             "${startTime!.hour.toString().padLeft(2, '0')}:${startTime!.minute.toString().padLeft(2, '0')}",
//         "endTime":
//             "${endTime!.hour.toString().padLeft(2, '0')}:${endTime!.minute.toString().padLeft(2, '0')}",
//         "createdAt": Timestamp.now(),
//       });

//       /// 2️⃣ CONVERT TO DATE FOR SCHEDULER
//       final startDateTime = _convertToDateTime(startTime!, selectedDay);

//       /// 3️⃣ SCHEDULE NOTIFICATIONS
//       await TimetableScheduler.scheduleTimetable(
//         idBase: docRef.id.hashCode,
//         course: courseCtrl.text,
//         day: selectedDay,
//         startTime:
//             "${startTime!.hour.toString().padLeft(2, '0')}:${startTime!.minute.toString().padLeft(2, '0')}",
//       );

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Timetable saved & notifications set")),
//       );

//       Navigator.pop(context);
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Error: $e")),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Create Timetable")),

//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             TextField(
//               controller: courseCtrl,
//               decoration: const InputDecoration(labelText: "Course"),
//             ),

//             TextField(
//               controller: roomCtrl,
//               decoration: const InputDecoration(labelText: "Room"),
//             ),

//             const SizedBox(height: 10),

//             DropdownButtonFormField(
//               value: selectedDay,
//               items: days
//                   .map((d) => DropdownMenuItem(value: d, child: Text(d)))
//                   .toList(),
//               onChanged: (v) {
//                 setState(() {
//                   selectedDay = v!;
//                 });
//               },
//               decoration: const InputDecoration(labelText: "Day"),
//             ),

//             const SizedBox(height: 10),

//             Row(
//               children: [
//                 Expanded(
//                   child: ElevatedButton(
//                     onPressed: () => pickTime(true),
//                     child: Text(startTime == null
//                         ? "Start Time"
//                         : startTime!.format(context)),
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: ElevatedButton(
//                     onPressed: () => pickTime(false),
//                     child: Text(endTime == null
//                         ? "End Time"
//                         : endTime!.format(context)),
//                   ),
//                 ),
//               ],
//             ),

//             const SizedBox(height: 20),

//             ElevatedButton(
//               onPressed: saveTimetable,
//               child: const Text("Save Timetable"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:attendance_app/core/services/timetable_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class CreateTimetableScreen extends StatefulWidget {
  const CreateTimetableScreen({super.key});

  @override
  State<CreateTimetableScreen> createState() => _CreateTimetableScreenState();
}

class _CreateTimetableScreenState extends State<CreateTimetableScreen> {
  final courseCtrl = TextEditingController();
  final roomCtrl = TextEditingController();

  String selectedDay = "Monday";
  TimeOfDay? startTime;
  TimeOfDay? endTime;

  /// 🔥 NOW INCLUDES WEEKENDS
  final days = [
    "Monday",
    "Tuesday",
    "Wednesday",
    "Thursday",
    "Friday",
    "Saturday",
    "Sunday",
  ];

  Future<void> pickTime(bool isStart) async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time != null) {
      setState(() {
        if (isStart) {
          startTime = time;
        } else {
          endTime = time;
        }
      });
    }
  }

  /// 🔥 CONVERT TIME PROPERLY
  DateTime _convertToDateTime(TimeOfDay time, String day) {
    final now = DateTime.now();

    final daysMap = {
      "Monday": DateTime.monday,
      "Tuesday": DateTime.tuesday,
      "Wednesday": DateTime.wednesday,
      "Thursday": DateTime.thursday,
      "Friday": DateTime.friday,
      "Saturday": DateTime.saturday,
      "Sunday": DateTime.sunday,
    };

    DateTime date = DateTime(
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    while (date.weekday != daysMap[day]) {
      date = date.add(const Duration(days: 1));
    }

    return date;
  }

  // Future<void> saveTimetable() async {
  //   final user = FirebaseAuth.instance.currentUser!;

  //   if (courseCtrl.text.isEmpty ||
  //       roomCtrl.text.isEmpty ||
  //       startTime == null ||
  //       endTime == null) {
  //     ScaffoldMessenger.of(
  //       context,
  //     ).showSnackBar(const SnackBar(content: Text("Fill all fields")));
  //     return;
  //   }

  //   try {
  //     /// 1️⃣ SAVE TO FIRESTORE
  //     final docRef = await FirebaseFirestore.instance.collection("timetables").add({
  //       "lecturerId": user.uid,
  //       "course": courseCtrl.text,
  //       "room": roomCtrl.text,
  //       "day": selectedDay,
  //       "startTime":
  //           "${startTime!.hour.toString().padLeft(2, '0')}:${startTime!.minute.toString().padLeft(2, '0')}",
  //       "endTime":
  //           "${endTime!.hour.toString().padLeft(2, '0')}:${endTime!.minute.toString().padLeft(2, '0')}",
  //       "createdAt": Timestamp.now(),
  //     });

  //     /// 2️⃣ CONVERT TO DATE FOR SCHEDULER
  //     final startDateTime = _convertToDateTime(startTime!, selectedDay);

  //     /// 3️⃣ SCHEDULE NOTIFICATIONS
  //     await TimetableScheduler.scheduleTimetable(
  //       idBase: docRef.id.hashCode,
  //       course: courseCtrl.text,
  //       day: selectedDay,
  //       startTime:
  //           "${startTime!.hour.toString().padLeft(2, '0')}:${startTime!.minute.toString().padLeft(2, '0')}",
  //     );

  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text("Timetable saved & notifications set")),
  //     );

  //     Navigator.pop(context);
  //   } catch (e) {
  //     ScaffoldMessenger.of(
  //       context,
  //     ).showSnackBar(SnackBar(content: Text("Error: $e")));
  //   }
  // }

  Future<void> saveTimetable() async {
    final user = FirebaseAuth.instance.currentUser!;

    if (courseCtrl.text.isEmpty ||
        roomCtrl.text.isEmpty ||
        startTime == null ||
        endTime == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Fill all fields")));
      return;
    }

    final start =
        "${startTime!.hour.toString().padLeft(2, '0')}:${startTime!.minute.toString().padLeft(2, '0')}";
    final end =
        "${endTime!.hour.toString().padLeft(2, '0')}:${endTime!.minute.toString().padLeft(2, '0')}";

    try {
      final collection = FirebaseFirestore.instance.collection("timetables");

      // =========================
      // 🚫 CHECK COURSE DUPLICATE
      // =========================
      final existingCourse = await collection
          .where("course", isEqualTo: courseCtrl.text)
          .where("lecturerId", isEqualTo: user.uid)
          .get();

      if (existingCourse.docs.isNotEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Course already exists")));
        return;
      }

      // =========================
      // 🚫 CHECK TIME CONFLICT
      // =========================
      final sameDay = await collection
          .where("day", isEqualTo: selectedDay)
          .get();

      for (var doc in sameDay.docs) {
        final data = doc.data();

        final existingStart = data['startTime'];
        final existingEnd = data['endTime'];

        // simple overlap check
        if (!(end.compareTo(existingStart) <= 0 ||
            start.compareTo(existingEnd) >= 0)) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                "Time clash with ${data['course']} in room ${data['room']}",
              ),
            ),
          );
          return;
        }
      }

      // =========================
      // 🚫 ROOM CONFLICT
      // =========================
      final sameRoom = await collection
          .where("room", isEqualTo: roomCtrl.text)
          .where("day", isEqualTo: selectedDay)
          .get();

      for (var doc in sameRoom.docs) {
        final data = doc.data();

        final existingStart = data['startTime'];
        final existingEnd = data['endTime'];

        if (!(end.compareTo(existingStart) <= 0 ||
            start.compareTo(existingEnd) >= 0)) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Room already occupied")),
          );
          return;
        }
      }

      // =========================
      // ✅ SAVE (NO DUPLICATE ID)
      // =========================
      final docId = "${courseCtrl.text}_${selectedDay}_$start";

      await collection.doc(docId).set({
        "lecturerId": user.uid,
        "course": courseCtrl.text,
        "room": roomCtrl.text,
        "day": selectedDay,
        "startTime": start,
        "endTime": end,
        "createdAt": Timestamp.now(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Timetable saved successfully")),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Timetable")),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: courseCtrl,
              decoration: const InputDecoration(labelText: "Course"),
            ),

            TextField(
              controller: roomCtrl,
              decoration: const InputDecoration(labelText: "Room"),
            ),

            const SizedBox(height: 10),

            DropdownButtonFormField(
              initialValue: selectedDay,
              items: days
                  .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                  .toList(),
              onChanged: (v) {
                setState(() {
                  selectedDay = v!;
                });
              },
              decoration: const InputDecoration(labelText: "Day"),
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => pickTime(true),
                    child: Text(
                      startTime == null
                          ? "Start Time"
                          : startTime!.format(context),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => pickTime(false),
                    child: Text(
                      endTime == null ? "End Time" : endTime!.format(context),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: saveTimetable,
              child: const Text("Save Timetable"),
            ),
          ],
        ),
      ),
    );
  }
}
