import 'package:flutter/material.dart';
import 'package:flutter_performance_monitor_platform/flutter_performance_monitor_platform.dart';

void main() {
  runApp(const PlatformExampleApp());
}

class PlatformExampleApp extends StatefulWidget {
  const PlatformExampleApp({super.key});

  @override
  State<PlatformExampleApp> createState() => _PlatformExampleAppState();
}

class _PlatformExampleAppState extends State<PlatformExampleApp> {
  String _memory = 'Unknown';

  @override
  void initState() {
    super.initState();
    _loadMemory();
  }

  Future<void> _loadMemory() async {
    final memory =
        await FlutterPerformanceMonitorPlatform.instance.getMemoryMb();
    setState(() {
      _memory = memory == null ? 'Unavailable' : '${memory.round()} MB';
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Platform Plugin Example')),
        body: Center(child: Text('Memory: $_memory')),
      ),
    );
  }
}
