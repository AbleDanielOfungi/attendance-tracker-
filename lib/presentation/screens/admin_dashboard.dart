
// import 'package:attendance_app/presentation/screens/create_user.dart';
// import 'package:attendance_app/presentation/screens/login_screen.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:fl_chart/fl_chart.dart';

// class AdminDashboard extends StatefulWidget {
//   const AdminDashboard({super.key});

//   @override
//   State<AdminDashboard> createState() => _AdminDashboardState();
// }

// class _AdminDashboardState extends State<AdminDashboard> {
//   final firestore = FirebaseFirestore.instance;

//   String searchQuery = "";

//   // =========================
//   // 📊 FETCH STATS
//   // =========================
//   Future<Map<String, int>> getStats() async {
//     final users = await firestore.collection("users").get();
//     final sessions = await firestore.collection("sessions").get();

//     int students =
//         users.docs.where((u) => u['role'] == "student").length;

//     int lecturers =
//         users.docs.where((u) => u['role'] == "lecturer").length;

//     return {
//       "students": students,
//       "lecturers": lecturers,
//       "sessions": sessions.docs.length,
//     };
//   }

//   // =========================
//   // 👤 SAFE DISPLAY NAME
//   // =========================
//   String displayName(Map<String, dynamic> data) {
//     if (data['name'] != null &&
//         data['name'].toString().isNotEmpty) {
//       return data['name'];
//     }

//     if (data['email'] != null) {
//       return data['email'].split('@')[0];
//     }

//     return "Unknown";
//   }

//   // =========================
//   // 🚪 LOGOUT
//   // =========================
//   void logout() async {
//     await FirebaseAuth.instance.signOut();

//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (_) => const LoginScreen()),
//     );
//   }

//   // =========================
//   // 📊 CHART
//   // =========================
//   Widget buildChart(Map<String, int> stats) {
//     return SizedBox(
//       height: 200,
//       child: BarChart(
//         BarChartData(
//           titlesData: FlTitlesData(show: false),
//           borderData: FlBorderData(show: false),
//           barGroups: [
//             BarChartGroupData(x: 0, barRods: [
//               BarChartRodData(toY: stats['students']!.toDouble())
//             ]),
//             BarChartGroupData(x: 1, barRods: [
//               BarChartRodData(toY: stats['lecturers']!.toDouble())
//             ]),
//             BarChartGroupData(x: 2, barRods: [
//               BarChartRodData(toY: stats['sessions']!.toDouble())
//             ]),
//           ],
//         ),
//       ),
//     );
//   }

//   // =========================
//   // 👥 USERS LIST
//   // =========================
//   Widget usersList() {
//     return StreamBuilder(
//       stream: firestore.collection("users").snapshots(),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) {
//           return const Center(child: CircularProgressIndicator());
//         }

//         final docs = snapshot.data!.docs.where((doc) {
//           final data = doc.data();
//           final name = displayName(data).toLowerCase();

//           return name.contains(searchQuery.toLowerCase());
//         }).toList();

//         return ListView.builder(
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           itemCount: docs.length,
//           itemBuilder: (context, index) {
//             final data = docs[index].data();

//             return Card(
//               child: ListTile(
//                 leading: CircleAvatar(
//                   child: Text(
//                     displayName(data)[0].toUpperCase(),
//                   ),
//                 ),
//                 title: Text(displayName(data)),
//                 subtitle: Text(data['email'] ?? "No Email"),
//                 trailing: Text(
//                   data['role'] ?? "",
//                   style: const TextStyle(fontWeight: FontWeight.bold),
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   // =========================
//   // 📦 BUILD
//   // =========================
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Admin Dashboard"),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.logout),
//             onPressed: logout,
//           )
//         ],
//       ),

//       floatingActionButton: FloatingActionButton.extended(
//         icon: const Icon(Icons.person_add),
//         label: const Text("Create User"),
//         onPressed: () {
//           Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (_) => const CreateUserScreen(),
//             ),
//           );
//         },
//       ),

//       body: FutureBuilder<Map<String, int>>(
//         future: getStats(),
//         builder: (context, snapshot) {
//           if (!snapshot.hasData) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           final stats = snapshot.data!;

//           return SingleChildScrollView(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               children: [
//                 // =========================
//                 // HEADER
//                 // =========================
//                 Container(
//                   padding: const EdgeInsets.all(20),
//                   decoration: const BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: [Colors.deepPurple, Colors.blue],
//                     ),
//                     borderRadius: BorderRadius.all(Radius.circular(20)),
//                   ),
//                   child: const Align(
//                     alignment: Alignment.centerLeft,
//                     child: Text(
//                       "Admin Control Panel",
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 20,
//                       ),
//                     ),
//                   ),
//                 ),

//                 const SizedBox(height: 20),

//                 // =========================
//                 // STATS CARDS
//                 // =========================
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                   children: [
//                     _card("Students", stats['students'].toString(),
//                         Icons.school),
//                     _card("Lecturers", stats['lecturers'].toString(),
//                         Icons.person),
//                     _card("Sessions", stats['sessions'].toString(),
//                         Icons.class_),
//                   ],
//                 ),

//                 const SizedBox(height: 20),

//                 // =========================
//                 // CHART
//                 // =========================
//                 buildChart(stats),

//                 const SizedBox(height: 20),

//                 // =========================
//                 // SEARCH
//                 // =========================
//                 TextField(
//                   decoration: const InputDecoration(
//                     hintText: "Search users...",
//                     prefixIcon: Icon(Icons.search),
//                   ),
//                   onChanged: (v) {
//                     setState(() {
//                       searchQuery = v;
//                     });
//                   },
//                 ),

//                 const SizedBox(height: 20),

//                 const Align(
//                   alignment: Alignment.centerLeft,
//                   child: Text(
//                     "Users",
//                     style: TextStyle(fontWeight: FontWeight.bold),
//                   ),
//                 ),

//                 const SizedBox(height: 10),

//                 // =========================
//                 // USERS LIST
//                 // =========================
//                 usersList(),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }

//   // =========================
//   // 🧱 CARD
//   // =========================
//   Widget _card(String title, String value, IconData icon) {
//     return Card(
//       child: Container(
//         width: 110,
//         padding: const EdgeInsets.all(12),
//         child: Column(
//           children: [
//             Icon(icon),
//             Text(value,
//                 style:
//                     const TextStyle(fontWeight: FontWeight.bold)),
//             Text(title),
//           ],
//         ),
//       ),
//     );
//   }
// }


import 'package:attendance_app/presentation/screens/create_user.dart';
import 'package:attendance_app/presentation/screens/login_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final firestore = FirebaseFirestore.instance;

  String searchQuery = "";

  // =========================
  // 📊 STATS
  // =========================
  Future<Map<String, int>> getStats() async {
    final users = await firestore.collection("users").get();
    final sessions = await firestore.collection("sessions").get();

    int students =
        users.docs.where((u) => u['role'] == "student").length;

    int lecturers =
        users.docs.where((u) => u['role'] == "lecturer").length;

    int admins =
        users.docs.where((u) => u['role'] == "admin").length;

    return {
      "students": students,
      "lecturers": lecturers,
      "admins": admins,
      "sessions": sessions.docs.length,
    };
  }

  // =========================
  // 👤 SAFE NAME
  // =========================
  String displayName(Map<String, dynamic> data) {
    if (data['name'] != null &&
        data['name'].toString().isNotEmpty) {
      return data['name'];
    }

    if (data['email'] != null) {
      return data['email'].split('@')[0];
    }

    return "Unknown";
  }

  // =========================
  // ✏️ EDIT USER
  // =========================
  void editUser(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    final nameCtrl =
        TextEditingController(text: data['name'] ?? "");
    final emailCtrl =
        TextEditingController(text: data['email'] ?? "");
    String role = data['role'] ?? "student";

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit User"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: "Name"),
            ),
            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(labelText: "Email"),
            ),
            DropdownButtonFormField(
              initialValue: role,
              items: ["student", "lecturer", "admin"]
                  .map((r) => DropdownMenuItem(
                        value: r,
                        child: Text(r),
                      ))
                  .toList(),
              onChanged: (v) => role = v!,
              decoration: const InputDecoration(labelText: "Role"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              await firestore
                  .collection("users")
                  .doc(doc.id)
                  .update({
                "name": nameCtrl.text,
                "email": emailCtrl.text,
                "role": role,
              });

              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("User updated")),
              );
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  // =========================
  // 🗑 DELETE USER
  // =========================
  void deleteUser(String userId) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete User"),
        content:
            const Text("Are you sure you want to delete this user?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style:
                ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await firestore
                  .collection("users")
                  .doc(userId)
                  .delete();

              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("User deleted")),
              );
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  // =========================
  // 🚪 LOGOUT
  // =========================
  void logout() async {
    await FirebaseAuth.instance.signOut();

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  // =========================
  // 📊 CHART
  // =========================
  Widget buildChart(Map<String, int> stats) {
    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          titlesData: FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: [
            _bar(0, stats['students']!),
            _bar(1, stats['lecturers']!),
            _bar(2, stats['admins']!),
          ],
        ),
      ),
    );
  }

  BarChartGroupData _bar(int x, int y) {
    return BarChartGroupData(
      x: x,
      barRods: [BarChartRodData(toY: y.toDouble())],
    );
  }

  // =========================
  // 👥 USERS LIST
  // =========================
  Widget usersList() {
    return StreamBuilder(
      stream: firestore.collection("users").snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const CircularProgressIndicator();
        }

        final docs = snapshot.data!.docs.where((doc) {
          final data = doc.data();
          final name = displayName(data).toLowerCase();

          return name.contains(searchQuery.toLowerCase());
        }).toList();

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: docs.length,
          itemBuilder: (context, i) {
            final doc = docs[i];
            final data = doc.data();

            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  child: Text(
                    displayName(data)[0].toUpperCase(),
                  ),
                ),
                title: Text(displayName(data)),
                subtitle: Text(data['email'] ?? ""),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(data['role'] ?? ""),

                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => editUser(doc),
                    ),

                    IconButton(
                      icon: const Icon(Icons.delete,
                          color: Colors.red),
                      onPressed: () => deleteUser(doc.id),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // =========================
  // 🧱 CARD
  // =========================
  Widget _card(String title, String value, IconData icon) {
    return Card(
      child: Container(
        width: 100,
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon),
            Text(value,
                style:
                    const TextStyle(fontWeight: FontWeight.bold)),
            Text(title),
          ],
        ),
      ),
    );
  }

  // =========================
  // 🧱 UI BUILD
  // =========================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: logout,
          )
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.person_add),
        label: const Text("Create User"),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const CreateUserScreen(),
            ),
          );
        },
      ),

      body: FutureBuilder<Map<String, int>>(
        future: getStats(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const CircularProgressIndicator();
          }

          final stats = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // HEADER
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.deepPurple, Colors.blue],
                    ),
                    borderRadius:
                        BorderRadius.all(Radius.circular(20)),
                  ),
                  child: const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Admin Control Panel",
                      style: TextStyle(
                          color: Colors.white, fontSize: 20),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceEvenly,
                  children: [
                    _card("Students",
                        stats['students'].toString(), Icons.school),
                    _card("Lecturers",
                        stats['lecturers'].toString(), Icons.person),
                    _card("Admins",
                        stats['admins'].toString(), Icons.admin_panel_settings),
                  ],
                ),

                const SizedBox(height: 20),

                buildChart(stats),

                const SizedBox(height: 20),

                TextField(
                  decoration: const InputDecoration(
                    hintText: "Search users...",
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) =>
                      setState(() => searchQuery = v),
                ),

                const SizedBox(height: 20),

                usersList(),
              ],
            ),
          );
        },
      ),
    );
  }
}