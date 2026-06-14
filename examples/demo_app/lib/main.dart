import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_performance_manager/flutter_performance_manager.dart';
import 'package:flutter_performance_manager/dio.dart';

import 'screens/home_page.dart';
import 'screens/student_details_page.dart';
import 'services/student_api.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PerformanceMonitor.initialize();
  runApp(const DemoApp());
}

class DemoApp extends StatelessWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    final dio = Dio(BaseOptions(baseUrl: 'https://demo.api'));
    dio.interceptors.add(PerformanceInterceptor());

    return MaterialApp(
      title: 'Performance Demo',
      navigatorObservers: [
        if (PerformanceMonitor.navigatorObserver != null)
          PerformanceMonitor.navigatorObserver!,
      ],
      initialRoute: HomePage.routeName,
      routes: {
        HomePage.routeName: (_) => HomePage(api: StudentApi(dio: dio)),
        StudentDetailsPage.routeName: (_) => const StudentDetailsPage(),
      },
    );
  }
}
