import 'package:flutter/material.dart';
import 'package:flutter_performance_monitor/flutter_performance_monitor.dart';

import '../services/student_api.dart';
import '../widgets/attendance_widget.dart';
import '../widgets/student_card.dart';
import 'student_details_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.api});

  static const routeName = 'HomePage';

  final StudentApi api;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<String> _students = [];
  int _tick = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final students = await widget.api.fetchStudents();
    if (!mounted) return;
    setState(() => _students = students);
  }

  void _triggerRebuilds() {
    setState(() => _tick++);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('HomePage')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TrackRebuild(
            name: 'AttendanceWidget',
            child: AttendanceWidget(api: widget.api, tick: _tick),
          ),
          const SizedBox(height: 16),
          ..._students.map(
            (name) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TrackRebuild(
                name: 'StudentCard',
                child: StudentCard(
                  name: name,
                  onTap: () => Navigator.pushNamed(
                    context,
                    StudentDetailsPage.routeName,
                    arguments: name,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _triggerRebuilds,
        child: const Icon(Icons.refresh),
      ),
    );
  }
}
