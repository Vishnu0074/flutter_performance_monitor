import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_performance_monitor/dio.dart';
import 'package:flutter_performance_monitor/flutter_performance_monitor.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize monitoring with all tracking enabled
  await PerformanceMonitor.initialize(
    const PerformanceConfig(
      enableFrameTracking: true,
      enableRebuildTracking: true,
      enableNavigationTracking: true,
      enableNetworkTracking: true,
      enableMemoryTracking: true,
      port: 9876,
    ),
  );

  runApp(const PerformanceExampleApp());
}

class PerformanceExampleApp extends StatelessWidget {
  const PerformanceExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Performance Monitor',
      // Track navigation between screens
      navigatorObservers: [
        if (PerformanceMonitor.navigatorObserver != null)
          PerformanceMonitor.navigatorObserver!,
      ],
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _counter = 0;
  String _networkResult = '';
  final Dio _dio = Dio();

  @override
  void initState() {
    super.initState();

    // Track network requests via Dio interceptor
    _dio.interceptors.add(PerformanceInterceptor());
  }

  Future<void> _makeNetworkRequest() async {
    try {
      final response = await _dio.get('https://jsonplaceholder.typicode.com/todos/1');
      setState(() {
        _networkResult = 'Status: ${response.statusCode}';
      });
    } catch (e) {
      setState(() {
        _networkResult = 'Error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Performance Monitor Example'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Track widget rebuilds by wrapping with TrackRebuild
            TrackRebuild(
              name: 'CounterWidget',
              child: Column(
                children: [
                  const Text('Counter (triggers rebuilds)'),
                  Text(
                    '$_counter',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => setState(() => _counter++),
              child: const Text('Increment (triggers rebuild)'),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DetailsPage()),
              ),
              child: const Text('Open Details Page'),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _makeNetworkRequest,
              child: const Text('Make Network Request'),
            ),
            if (_networkResult.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(_networkResult),
            ],
          ],
        ),
      ),
    );
  }
}

class DetailsPage extends StatelessWidget {
  const DetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Details Page'),
      ),
      body: const Center(
        child: Text(
          'Navigation to this page is tracked.\n'
          'Go back to see screen time metrics.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
