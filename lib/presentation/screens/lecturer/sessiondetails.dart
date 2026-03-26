// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';

// class SessionDetailsScreen extends StatelessWidget {
//   final String sessionId;
//   const SessionDetailsScreen({super.key, required this.sessionId});

//   @override
//   Widget build(BuildContext context) {
//     final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//     return Scaffold(
//       appBar: AppBar(title: const Text("Session Details")),
//       body: StreamBuilder<QuerySnapshot>(
//         stream: _firestore
//             .collection("attendance")
//             .where("sessionId", isEqualTo: sessionId)
//             .snapshots(),
//         builder: (context, snapshot) {
//           if (!snapshot.hasData)
//             return const Center(child: CircularProgressIndicator());

//           final attendanceDocs = snapshot.data!.docs;

//           if (attendanceDocs.isEmpty) {
//             return const Center(child: Text("No attendance recorded yet"));
//           }

//           return ListView.builder(
//             itemCount: attendanceDocs.length,
//             itemBuilder: (context, index) {
//               final record = attendanceDocs[index];
//               final studentId = record['studentId'];
//               final time = (record['time'] as Timestamp).toDate();

//               return Card(
//                 margin: const EdgeInsets.all(8),
//                 child: ListTile(
//                   leading: const Icon(Icons.person),
//                   title: Text("Student ID: $studentId"),
//                   subtitle: Text("Time: $time"),
//                 ),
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
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class SessionDetailsScreen extends StatefulWidget {
  final String sessionId;
  const SessionDetailsScreen({super.key, required this.sessionId});

  @override
  State<SessionDetailsScreen> createState() => _SessionDetailsScreenState();
}

class _SessionDetailsScreenState extends State<SessionDetailsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String searchQuery = "";

  /// ✅ CACHE USERS FUTURE (FIXES INFINITE LOADING)
  late Future<Map<String, String>> _usersFuture;

  @override
  void initState() {
    super.initState();
    _usersFuture = _fetchUserEmails();
  }

  /// 🔥 FETCH USERS ONCE
  Future<Map<String, String>> _fetchUserEmails() async {
    final snapshot = await _firestore.collection("users").get();

    final Map<String, String> usersMap = {};

    for (var doc in snapshot.docs) {
      final data = doc.data();
      usersMap[doc.id] = data['email'] ?? "No email";
    }

    return usersMap;
  }

  /// 📄 EXPORT TO PDF
  Future<void> exportToPDF(
    List<QueryDocumentSnapshot> records,
    Map<String, String> usersMap,
  ) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (context) {
          return pw.Column(
            children: records.map((record) {
              final data = record.data() as Map<String, dynamic>;

              final email = usersMap[data['studentId']] ?? "No email";

              final time = (data['time'] as Timestamp).toDate().toString();

              return pw.Text("$email - $time");
            }).toList(),
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Session Details"),
        actions: [
          /// 📄 EXPORT BUTTON
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () async {
              final snapshot = await _firestore
                  .collection("attendance")
                  .where("sessionId", isEqualTo: widget.sessionId)
                  .get();

              final usersMap = await _usersFuture;

              exportToPDF(snapshot.docs, usersMap);
            },
          ),
        ],
      ),

      body: FutureBuilder<Map<String, String>>(
        future: _usersFuture,
        builder: (context, userSnap) {
          if (userSnap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (userSnap.hasError) {
            return const Center(child: Text("Failed to load users"));
          }

          final usersMap = userSnap.data ?? {};

          return Column(
            children: [
              /// 🔍 SEARCH BAR
              Padding(
                padding: const EdgeInsets.all(10),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: "Search by email...",
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value.toLowerCase();
                    });
                  },
                ),
              ),

              /// 📋 ATTENDANCE LIST
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: _firestore
                      .collection("attendance")
                      .where("sessionId", isEqualTo: widget.sessionId)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return const Center(
                        child: Text("Error loading attendance"),
                      );
                    }

                    final docs = snapshot.data?.docs ?? [];

                    /// 🔍 FILTER
                    final records = docs.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;

                      final email = usersMap[data['studentId']] ?? "";

                      return email.toLowerCase().contains(searchQuery);
                    }).toList();

                    if (records.isEmpty) {
                      return const Center(child: Text("No students found"));
                    }

                    return ListView.builder(
                      itemCount: records.length,
                      itemBuilder: (context, index) {
                        final record = records[index];
                        final data = record.data() as Map<String, dynamic>;

                        final email = usersMap[data['studentId']] ?? "No email";

                        final time = (data['time'] as Timestamp).toDate();

                        return Card(
                          margin: const EdgeInsets.symmetric(
                            vertical: 6,
                            horizontal: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            leading: const CircleAvatar(
                              child: Icon(Icons.person),
                            ),
                            title: Text(email),
                            subtitle: Text("Time: $time"),

                            /// 🗑 DELETE
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                await _firestore
                                    .collection("attendance")
                                    .doc(record.id)
                                    .delete();

                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Record deleted"),
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
