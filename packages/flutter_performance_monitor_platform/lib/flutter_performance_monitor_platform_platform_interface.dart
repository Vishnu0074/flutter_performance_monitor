import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'flutter_performance_monitor_platform_method_channel.dart';

abstract class FlutterPerformanceMonitorPlatformPlatform
    extends PlatformInterface {
  FlutterPerformanceMonitorPlatformPlatform() : super(token: _token);

  static final Object _token = Object();

  static FlutterPerformanceMonitorPlatformPlatform _instance =
      MethodChannelFlutterPerformanceMonitorPlatform();

  static FlutterPerformanceMonitorPlatformPlatform get instance => _instance;

  static set instance(FlutterPerformanceMonitorPlatformPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<double?> getMemoryMb() {
    throw UnimplementedError('getMemoryMb() has not been implemented.');
  }
}
