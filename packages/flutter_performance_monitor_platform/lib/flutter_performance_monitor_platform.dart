import 'flutter_performance_monitor_platform_platform_interface.dart';

class FlutterPerformanceMonitorPlatform {
  FlutterPerformanceMonitorPlatform._();

  static final FlutterPerformanceMonitorPlatform instance =
      FlutterPerformanceMonitorPlatform._();

  static FlutterPerformanceMonitorPlatformPlatform get _platform =>
      FlutterPerformanceMonitorPlatformPlatform.instance;

  Future<double?> getMemoryMb() => _platform.getMemoryMb();
}
