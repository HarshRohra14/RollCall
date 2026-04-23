import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ViewAttendanceAll extends StatelessWidget {
  final String code, uid;
  final List<dynamic> students;
  const ViewAttendanceAll({
    Key? key,
    required this.code,
    required this.uid,
    required this.students,
  }) : super(key : key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ViewAttendanceAllScreen(code: code, uid: uid, students: students,),
    );
  }
}

class ViewAttendanceAllScreen extends StatefulWidget {

  final String code, uid;
  final List<dynamic> students;
  const ViewAttendanceAllScreen({
    Key? key,
    required this.code,
    required this.uid,
    required this.students,
  }) : super(key : key);

  @override
  _ViewAttendanceAllScreenState createState() => _ViewAttendanceAllScreenState();
}

class _ViewAttendanceAllScreenState extends State<ViewAttendanceAllScreen> {

  var db = FirebaseFirestore.instance;
  late double _height;
  String _selectedFilter = 'All';
  Map<String, String> _studentNames = {};

  @override
  void initState() {
    super.initState();
    _fetchStudentNames();
  }

  void _fetchStudentNames() async {
    var snapshot = await db.collection('users').where('role', isEqualTo: 'student').get();
    Map<String, String> names = {};
    for (var doc in snapshot.docs) {
      var data = doc.data() as Map<String, dynamic>;
      if (data['rollno'] != null && data['name'] != null) {
        names[data['rollno'].toString()] = data['name'].toString();
      }
    }
    if (mounted) {
      setState(() {
        _studentNames = names;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    _height = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.code}'),
        actions: [
          Center(
            child: Text(
              _selectedFilter == 'All' ? 'Filter' : _selectedFilter,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          PopupMenuButton<String>(
            icon: Icon(Icons.filter_list),
            onSelected: (String result) {
              setState(() {
                _selectedFilter = result;
              });
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(value: 'All', child: Text('All')),
              const PopupMenuItem<String>(value: 'Below 35%', child: Text('Below 35%')),
              const PopupMenuItem<String>(value: 'Below 50%', child: Text('Below 50%')),
              const PopupMenuItem<String>(value: 'Below 75%', child: Text('Below 75%')),
              const PopupMenuItem<String>(value: 'Above 75%', child: Text('Above 75%')),
            ],
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _buildBody(context)
          )
        ]
      )
    );
  }

  Widget _buildBody(BuildContext context) {
    if (widget.students.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Text(
            "No students enrolled yet.\nPlease enroll students first.", 
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, color: Colors.grey[600])
          ),
        )
      );
    }
    try {
      // Split widget.students into chunks of 10 for 'whereIn' limitation (optional but good practice)
      // For simplicity and since we don't have pagination, assuming <10 for this scale or relying on multiple queries.
      // Easiest robust fix without whereIn chunking: listen to all attendance docs and filter locally.
      return StreamBuilder(
        stream: db.collection('attendance').snapshots(),
        builder: (BuildContext context,AsyncSnapshot<QuerySnapshot> snapshot) {
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

          var allDocs = snapshot.data!.docs.where((doc) => widget.students.contains(doc.id)).toList();
          
          if (allDocs.isEmpty) {
              return Center(child: Padding(padding: EdgeInsets.all(20), child: Text("No attendance records found.", style: TextStyle(fontSize: 18, color: Colors.grey))));
          }

          // Find the longest attendance record to define columns
          List<dynamic> longestAttendance = [];
          for (var doc in allDocs) {
            var dataMap = doc.data() as Map<String, dynamic>?;
            if (dataMap != null && dataMap[widget.code] != null) {
              var arr = dataMap[widget.code]['attendance'] ?? [];
              if (arr.length > longestAttendance.length) {
                longestAttendance = arr;
              }
            }
          }

          if (longestAttendance.isEmpty) {
              return Center(child: Padding(padding: EdgeInsets.all(20), child: Text("No classes have been marked yet.", style: TextStyle(fontSize: 18, color: Colors.grey))));
          }

          var docs = allDocs;
          if (_selectedFilter != 'All') {
            int totalClasses = longestAttendance.length;
            docs = allDocs.where((doc) {
              if (totalClasses == 0) return true;
              var elementData = doc.data() as Map<String, dynamic>?;
              List<dynamic> elemAttendance = [];
              if (elementData != null && elementData[widget.code] != null) {
                elemAttendance = elementData[widget.code]['attendance'] ?? [];
              }
              int presentCount = 0;
              for (int i = 0; i < totalClasses; i++) {
                if (i < elemAttendance.length) {
                  if (elemAttendance[i]['attendance'] == true) {
                    presentCount++;
                  }
                }
              }
              double pct = (presentCount / totalClasses) * 100;

              if (_selectedFilter == 'Below 35%') return pct < 35.0;
              if (_selectedFilter == 'Below 50%') return pct < 50.0;
              if (_selectedFilter == 'Below 75%') return pct < 75.0;
              if (_selectedFilter == 'Above 75%') return pct >= 75.0;
              return true;
            }).toList();
          }

          if (docs.isEmpty) {
              return Center(child: Padding(padding: EdgeInsets.all(20), child: Text("No students match the criteria.", style: TextStyle(fontSize: 18, color: Colors.grey))));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              var element = docs[index];
              var elementData = element.data() as Map<String, dynamic>?;
              List<dynamic> elemAttendance = [];
              if (elementData != null && elementData[widget.code] != null) {
                elemAttendance = elementData[widget.code]['attendance'] ?? [];
              }
              
              int total = longestAttendance.length;
              int present = 0;
              for (int i = 0; i < total; i++) {
                if (i < elemAttendance.length) {
                  if (elemAttendance[i]['attendance'] == true) {
                    present++;
                  }
                }
              }
              int absent = total - present;
              double percentage = total == 0 ? 0.0 : (present / total);
              String name = _studentNames[element.id] ?? 'Unknown';

              return Card(
                elevation: 4,
                margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Theme(
                    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      title: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(name, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                Text("Roll No: ${element.id}", style: TextStyle(fontSize: 14, color: Colors.grey[700])),
                              ],
                            ),
                          ),
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 50,
                                height: 50,
                                child: CircularProgressIndicator(
                                  value: total == 0 ? 0 : percentage,
                                  strokeWidth: 5,
                                  backgroundColor: Colors.red[100],
                                  color: Colors.green,
                                ),
                              ),
                              Text("${(percentage * 100).toStringAsFixed(0)}%", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 12.0, bottom: 4.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Column(
                              children: [
                                Text("Total", style: TextStyle(color: Colors.grey[700])),
                                Text("$total", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            Column(
                              children: [
                                Text("Present", style: TextStyle(color: Colors.green)),
                                Text("$present", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green)),
                              ],
                            ),
                            Column(
                              children: [
                                Text("Absent", style: TextStyle(color: Colors.red)),
                                Text("$absent", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      children: [
                        Divider(color: Colors.grey[300]),
                        elemAttendance.isEmpty ? Padding(padding: EdgeInsets.all(16), child: Text("No records available.")) : 
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable( 
                            columnSpacing: 35,
                            columns: [
                              DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Periods', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
                            ],
                            rows: elemAttendance.map((rec) => 
                              DataRow(
                                cells: [
                                  DataCell(Text(rec['date'].toString().split('–')[0])),
                                  DataCell(Text(rec['hrs']?.toString() ?? '-')),
                                  DataCell(
                                    (!rec['attendance']) ? Icon(Icons.close, color: Colors.red) : Icon(Icons.check, color: Colors.green)
                                  )
                                ]
                              )
                            ).toList(),
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
    } catch (e) {
      print(e.toString());
      return Center(child: Text(e.toString()));
    }
  }

}
