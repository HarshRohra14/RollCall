import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ViewAttendanceStud extends StatelessWidget {
  final String code, uid;
  const ViewAttendanceStud({
    Key? key,
    required this.code,
    required this.uid,
  }) : super(key : key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ViewAttendanceStudScreen(code: code, uid: uid),
    );
  }
}

class ViewAttendanceStudScreen extends StatefulWidget {

  final String code, uid;
  const ViewAttendanceStudScreen({
    Key? key,
    required this.code,
    required this.uid,
  }) : super(key : key);

  @override
  _ViewAttendanceStudScreenState createState() => _ViewAttendanceStudScreenState();
}

class _ViewAttendanceStudScreenState extends State<ViewAttendanceStudScreen> {

  var db = FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.code}'),
      ),
      body: SingleChildScrollView(
        child: _buildBody(context)
      )
    );
  }

  Future<String> _fetchStudentName(String uidOrRollNo) async {
    // Try querying by rollno field (for newly created students from the UI)
    var query = await db.collection('users').where('rollno', isEqualTo: uidOrRollNo).limit(1).get();
    if (query.docs.isNotEmpty) {
      var data = query.docs[0].data() as Map<String, dynamic>?;
      if (data != null && data.containsKey('name') && data['name'].toString().isNotEmpty) {
        return data['name'];
      }
    }
    // Fallback: Check if the document ID itself is the rollno (for seeded/old students)
    var doc = await db.collection('users').doc(uidOrRollNo).get();
    if (doc.exists) {
      var data = doc.data() as Map<String, dynamic>?;
      if (data != null && data.containsKey('name') && data['name'].toString().isNotEmpty) {
        return data['name'];
      }
    }
    return 'Unknown Account';
  }

  Widget _buildBody(BuildContext context) {
    return FutureBuilder<String>(
      future: _fetchStudentName(widget.uid),
      builder: (context, userSnap) {
        String name = "Loading...";
        if (userSnap.connectionState == ConnectionState.done) {
          name = userSnap.data ?? "Unknown Account";
        }
        String rollno = widget.uid;
        return StreamBuilder(
          stream: db.collection('attendance').doc(widget.uid).snapshots(),
          builder: (BuildContext context, AsyncSnapshot<DocumentSnapshot> snapshot) {
            if (!snapshot.hasData || !snapshot.data!.exists) {
              return Center(child: CircularProgressIndicator());
            }
            
            var dataMap = snapshot.data!.data() as Map<String, dynamic>?;
            List<dynamic> data = [];
            if (dataMap != null && dataMap[widget.code] != null) {
              data = dataMap[widget.code]['attendance'] ?? [];
            }

            int total = data.length;
            int present = data.where((e) => e['attendance'] == true).length;
            int absent = total - present;
            double percentage = total == 0 ? 0.0 : (present / total);

            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    elevation: 4,
                    color: Colors.indigo[50],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Text(widget.code, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.indigo)),
                          SizedBox(height: 8),
                          Text("Student: $name", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                          Text("Roll No: $rollno", style: TextStyle(fontSize: 16, color: Colors.grey[700])),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          Text("Attendance Overview", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          SizedBox(height: 20),
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 120,
                                height: 120,
                                child: CircularProgressIndicator(
                                  value: total == 0 ? 0 : percentage,
                                  strokeWidth: 12,
                                  backgroundColor: Colors.red[100],
                                  color: Colors.green,
                                ),
                              ),
                              Text("${(percentage * 100).toStringAsFixed(1)}%", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Column(
                                children: [
                                  Text("Total", style: TextStyle(color: Colors.grey[700])),
                                  Text("$total", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                ],
                              ),
                              Column(
                                children: [
                                  Text("Present", style: TextStyle(color: Colors.green)),
                                  Text("$present", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green)),
                                ],
                              ),
                              Column(
                                children: [
                                  Text("Absent", style: TextStyle(color: Colors.red)),
                                  Text("$absent", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red)),
                                ],
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  Text("Detailed Records", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 10),
                  data.isEmpty ? Center(child: Text("No records available.")) : 
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable( 
                      columnSpacing: 25,
                      columns: [
                        DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Periods', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
                      ],
                      rows: data.map((element) => 
                        DataRow(
                          cells: [
                            DataCell(Text(element['date'].toString().split('–')[0])),
                            DataCell(Text(element['hrs'])),
                            DataCell(
                              (!element['attendance']) ? Icon(Icons.close, color: Colors.red) : Icon(Icons.check, color: Colors.green)
                            )
                          ]
                        )
                      ).toList(),
                    ),
                  )
                ],
              ),
            );
          },
        );
      }
    );
  }

}
