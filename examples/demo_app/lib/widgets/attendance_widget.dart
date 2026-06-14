import 'package:flutter/material.dart';

import '../services/student_api.dart';

class AttendanceWidget extends StatefulWidget {
  const AttendanceWidget({
    super.key,
    required this.api,
    required this.tick,
  });

  final StudentApi api;
  final int tick;

  @override
  State<AttendanceWidget> createState() => _AttendanceWidgetState();
}

class _AttendanceWidgetState extends State<AttendanceWidget> {
  Map<String, bool> _attendance = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant AttendanceWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tick != widget.tick) {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final data = await widget.api.fetchAttendance();
    if (!mounted) return;
    setState(() {
      _attendance = data;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Attendance', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (_loading)
              const CircularProgressIndicator()
            else
              ..._attendance.entries.map(
                (e) => Text('${e.key}: ${e.value ? 'Present' : 'Absent'}'),
              ),
          ],
        ),
      ),
    );
  }
}
