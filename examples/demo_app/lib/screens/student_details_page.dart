import 'package:flutter/material.dart';
import 'package:flutter_performance_manager/flutter_performance_manager.dart';

class StudentDetailsPage extends StatelessWidget {
  const StudentDetailsPage({super.key});

  static const routeName = 'StudentDetailsPage';

  @override
  Widget build(BuildContext context) {
    final name = ModalRoute.of(context)?.settings.arguments as String? ?? 'Student';

    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TrackRebuild(
            name: 'ProfileCard',
            child: Card(
              child: ListTile(
                title: Text(name),
                subtitle: const Text('Student details and performance demo'),
                leading: const CircleAvatar(child: Icon(Icons.person)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(
            20,
            (index) => ListTile(
              title: Text('Activity ${index + 1}'),
              subtitle: const Text('Sample list item for scroll performance'),
            ),
          ),
        ],
      ),
    );
  }
}
