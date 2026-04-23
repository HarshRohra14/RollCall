import 'package:attendance/pages/MarkAttendance.dart';
import 'package:attendance/pages/ViewAttendanceAll.dart';
import 'package:attendance/pages/ViewAttendanceStud.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Home extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late SharedPreferences prefs;
  bool _load = false;
  String? _uid, _role;

  @override
  void initState() {
    super.initState();
    _initPrefs();
  }

  void _initPrefs() async {
    try {
      prefs = await SharedPreferences.getInstance();
      setState(() {
        _uid = prefs.getString('userid');
        _role = prefs.getString('role');
      });
    } catch (e) {
      print(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    // Formatting the title based on role
    String title = 'Dashboard';
    if (_role == 'student') title = 'Student Dashboard';
    if (_role == 'staff') title = 'Teacher Dashboard';
    if (_role == 'admin') title = 'Admin Dashboard';

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.indigo,
        elevation: 0,
        actions: <Widget>[
          IconButton(
            icon: Icon(Icons.logout, color: Colors.white),
            tooltip: 'Logout',
            onPressed: () {
              setState(() { _load = true; }); 
              logout();
            },
          )
        ],
      ),
      body: _load 
          ? Center(child: CircularProgressIndicator()) 
          : (_role == null ? Center(child: CircularProgressIndicator()) : checkRole()),
      floatingActionButton: (_role == 'admin' || _role == 'staff')
          ? FloatingActionButton.extended(
              onPressed: _showAddCourseDialog,
              icon: Icon(Icons.add, color: Colors.white),
              label: Text("Add Course", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              backgroundColor: Colors.indigo,
            )
          : null,
    );
  }

  void logout() async {
    try {
      await FirebaseAuth.instance.signOut();
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      prefs.remove('email');
      prefs.remove('role');
      prefs.remove('userid');
      setState(() { _load = false; });
      Navigator.of(context).pushReplacementNamed('login');
    } catch (e) {
      setState(() { _load = false; });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  void _showAddCourseDialog() {
    TextEditingController courseCodeCtrl = TextEditingController();
    TextEditingController courseNameCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: Text("Create New Course", style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: courseCodeCtrl,
                decoration: InputDecoration(
                  labelText: "Course Code (e.g. CS101)",
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 15),
              TextField(
                controller: courseNameCtrl,
                decoration: InputDecoration(
                  labelText: "Course Name",
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                if (courseCodeCtrl.text.isNotEmpty && courseNameCtrl.text.isNotEmpty) {
                  await FirebaseFirestore.instance.collection('courses').doc(courseCodeCtrl.text).set({
                    'name': courseNameCtrl.text,
                    'staff': _role == 'staff' ? _uid : 'admin_created',
                    'students': [], // Initially empty students list
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Course '${courseNameCtrl.text}' Created Successfully!")));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Please fill all details!")));
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Text("Create", style: TextStyle(color: Colors.white)),
              ),
            )
          ],
        );
      }
    );
  }

  Widget checkRole() {
    switch (_role) {
      case 'student':
        return _buildStudentDashboard(FirebaseFirestore.instance.collection('courses').where('students', arrayContains: _uid).snapshots());
      case 'staff':
        return _buildCourseList(FirebaseFirestore.instance.collection('courses').where('staff', isEqualTo: _uid).snapshots(), 'staff');
      case 'admin':
        return _buildCourseList(FirebaseFirestore.instance.collection('courses').snapshots(), 'admin');
      default:
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 60, color: Colors.redAccent),
              SizedBox(height: 16),
              Text('Not a valid user role. Please login again.', style: TextStyle(fontSize: 18, color: Colors.black54)),
            ],
          ),
        );
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.book_outlined, size: 100, color: Colors.grey[400]),
            SizedBox(height: 20),
            Text(
              "No Courses Found",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.grey[700]),
            ),
            SizedBox(height: 10),
            Text(
              _role == 'student' 
                  ? "You are not enrolled in any courses yet. Ask your teacher to add you!"
                  : "Database is empty right now.\nClick the '+ Add Course' button below to create your first class.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey[500]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentDashboard(Stream<QuerySnapshot> courseStream) {
    return StreamBuilder<QuerySnapshot>(
      stream: courseStream,
      builder: (context, courseSnap) {
        if (!courseSnap.hasData) return Center(child: CircularProgressIndicator());
        var courses = courseSnap.data!.docs;
        if (courses.isEmpty) return _buildEmptyState();

        return StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance.collection('attendance').doc(_uid).snapshots(),
          builder: (context, attSnap) {
            if (!attSnap.hasData) return Center(child: CircularProgressIndicator());
            
            var attData = attSnap.data!.data() as Map<String, dynamic>? ?? {};

            int totalClasses = 0;
            int presentClasses = 0;

            for (var course in courses) {
              var cCode = course.id;
              if (attData.containsKey(cCode) && attData[cCode]['attendance'] != null) {
                List<dynamic> attList = attData[cCode]['attendance'];
                totalClasses += attList.length;
                presentClasses += attList.where((e) => e['attendance'] == true).length;
              }
            }
            double overallPct = totalClasses == 0 ? 0.0 : (presentClasses / totalClasses);

            return SingleChildScrollView(
              padding: EdgeInsets.all(16),
              physics: BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    elevation: 4,
                    color: Colors.indigo[50],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          Text("Overall Attendance", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.indigo)),
                          SizedBox(height: 20),
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 120,
                                height: 120,
                                child: CircularProgressIndicator(
                                  value: totalClasses == 0 ? 0 : overallPct,
                                  strokeWidth: 12,
                                  backgroundColor: Colors.red[100],
                                  color: Colors.green,
                                ),
                              ),
                              Text("${(overallPct * 100).toStringAsFixed(1)}%", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Column(
                                children: [
                                  Text("Total", style: TextStyle(color: Colors.grey[700])),
                                  Text("$totalClasses", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                ],
                              ),
                              Column(
                                children: [
                                  Text("Present", style: TextStyle(color: Colors.green)),
                                  Text("$presentClasses", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green)),
                                ],
                              ),
                              Column(
                                children: [
                                  Text("Absent", style: TextStyle(color: Colors.red)),
                                  Text("${totalClasses - presentClasses}", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red)),
                                ],
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  Text("Subjects Performance", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 10),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: courses.length,
                    itemBuilder: (context, index) {
                      var doc = courses[index];
                      var cCode = doc.id;
                      var name = doc['name'] ?? 'Unnamed Course';

                      int cTotal = 0;
                      int cPresent = 0;
                      if (attData.containsKey(cCode) && attData[cCode]['attendance'] != null) {
                        List<dynamic> cList = attData[cCode]['attendance'];
                        cTotal = cList.length;
                        cPresent = cList.where((e) => e['attendance'] == true).length;
                      }
                      double cPct = cTotal == 0 ? 0.0 : (cPresent / cTotal);

                      return Card(
                        elevation: 3,
                        shadowColor: Colors.black26,
                        margin: EdgeInsets.only(bottom: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        child: ListTile(
                          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          leading: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 45,
                                height: 45,
                                child: CircularProgressIndicator(
                                  value: cTotal == 0 ? 0 : cPct,
                                  strokeWidth: 4,
                                  backgroundColor: Colors.red[100],
                                  color: Colors.green,
                                ),
                              ),
                              Text("${(cPct * 100).toStringAsFixed(0)}%", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          title: Text(
                            name,
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Row(
                              children: [
                                Text("Code: $cCode", style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                                SizedBox(width: 10),
                                Text("• $cPresent/$cTotal", style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold)),
                              ],
                            )
                          ),
                          trailing: Icon(Icons.arrow_forward_ios, color: Colors.grey[400], size: 18),
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => ViewAttendanceStud(code: doc.id, uid: _uid!)));
                          },
                        ),
                      );
                    },
                  )
                ],
              )
            );
          }
        );
      }
    );
  }

  Widget _buildCourseList(Stream<QuerySnapshot> stream, String role) {
    return StreamBuilder<QuerySnapshot>(
      stream: stream,
      builder: (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}", style: TextStyle(color: Colors.red)));
        }
        if (!snapshot.hasData) {
          return Center(child: CircularProgressIndicator(color: Colors.indigo));
        }

        if (snapshot.data!.docs.isEmpty) {
          return _buildEmptyState();
        }

        return ListView.builder(
          physics: BouncingScrollPhysics(),
          padding: EdgeInsets.all(16),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            var doc = snapshot.data!.docs[index];
            return Card(
              elevation: 3,
              shadowColor: Colors.black26,
              margin: EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: ListTile(
                contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                leading: CircleAvatar(
                  radius: 25,
                  backgroundColor: Colors.indigo[100],
                  child: Icon(Icons.class_, color: Colors.indigo, size: 30),
                ),
                title: Text(
                  doc['name'] ?? 'Unnamed Course',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text("Course Code: ${doc.id}", style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                ),
                trailing: Icon(Icons.arrow_forward_ios, color: Colors.grey[400], size: 18),
                onTap: () {
                  if (role == 'student') {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => ViewAttendanceStud(code: doc.id, uid: _uid!)));
                  } else if (role == 'staff') {
                    staffDialog(doc.id, doc['students'] ?? []);
                  } else {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => ViewAttendanceAll(code: doc.id, uid: _uid!, students: doc['students'] ?? [])));
                  }
                },
              ),
            );
          },
        );
      },
    );
  }

  void staffDialog(String docId, List<dynamic> students) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Manage Course", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    IconButton(
                      icon: Icon(Icons.close, color: Colors.red),
                      onPressed: () => Navigator.of(context).pop(),
                    )
                  ],
                ),
                Divider(),
                SizedBox(height: 10),
                button('Enroll Student', docId, students, Icons.person_add, Colors.teal),
                SizedBox(height: 15),
                button('Unroll Student', docId, students, Icons.person_remove, Colors.red),
                SizedBox(height: 15),
                button('Mark Attendance', docId, students, Icons.check_circle_outline, Colors.orange),
                SizedBox(height: 15),
                button('View Attendance', docId, students, Icons.visibility, Colors.pinkAccent),
              ],
            ),
          ),
        );
      }
    );
  }

  void _showEnrollStudentDialog(String docId, List<dynamic> students) {
    TextEditingController studentIdCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: Text("Enroll Student", style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
          content: TextField(
            controller: studentIdCtrl,
            decoration: InputDecoration(
              labelText: "Student UID / Roll Number",
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                if (studentIdCtrl.text.isNotEmpty) {
                  String newStudent = studentIdCtrl.text.trim();
                  if (students.contains(newStudent)) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Student is already enrolled!")));
                    return;
                  }
                  
                  // Update students array in course
                  await FirebaseFirestore.instance.collection('courses').doc(docId).update({
                    'students': FieldValue.arrayUnion([newStudent])
                  });

                  // Ensure an attendance document exists for this student so 'View Attendance' works
                  var attRef = FirebaseFirestore.instance.collection('attendance').doc(newStudent);
                  var docSnap = await attRef.get();
                  if (!docSnap.exists) {
                    await attRef.set({}); // Creates empty map if it doesn't exist
                  }

                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Student '$newStudent' enrolled successfully!")));
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
              child: Text("Enroll", style: TextStyle(color: Colors.white)),
            )
          ],
        );
      }
    );
  }

  void _showUnrollStudentDialog(String docId, List<dynamic> students) {
    TextEditingController studentIdCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: Text("Unroll Student", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          content: TextField(
            controller: studentIdCtrl,
            decoration: InputDecoration(
              labelText: "Student UID / Roll Number",
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                if (studentIdCtrl.text.isNotEmpty) {
                  String student = studentIdCtrl.text.trim();
                  if (!students.contains(student)) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Student is not enrolled in this course!")));
                    return;
                  }
                  await FirebaseFirestore.instance.collection('courses').doc(docId).update({
                    'students': FieldValue.arrayRemove([student])
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Student '$student' unrolled successfully!")));
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: Text("Unroll", style: TextStyle(color: Colors.white)),
            )
          ],
        );
      }
    );
  }

  Widget button(String text, String docId, List<dynamic> students, IconData icon, Color color) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
          elevation: 2,
        ),
        icon: Icon(icon, color: Colors.white, size: 28),
        label: Text(text, style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
        onPressed: () {
          Navigator.pop(context); // Close manage dialog
          if (text == 'Enroll Student') {
            _showEnrollStudentDialog(docId, students);
          } else if (text == 'Unroll Student') {
            _showUnrollStudentDialog(docId, students);
          } else if (text == 'View Attendance') {
            Navigator.push(context, MaterialPageRoute(builder: (context) => ViewAttendanceAll(code: docId, uid: _uid!, students: students)));
          } else if (text == 'Mark Attendance') {
            Navigator.push(context, MaterialPageRoute(builder: (context) => MarkAttendance(code: docId, uid: _uid!, students: students)));
          }
        },
      ),
    );
  }
}
