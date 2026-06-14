import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'flutter_performance_monitor_platform_platform_interface.dart';

class MethodChannelFlutterPerformanceMonitorPlatform
    extends FlutterPerformanceMonitorPlatformPlatform {
  @visibleForTesting
  final methodChannel =
      const MethodChannel('flutter_performance_monitor_platform');

  @override
  Future<double?> getMemoryMb() async {
    final memory = await methodChannel.invokeMethod<num>('getMemoryMb');
    return memory?.toDouble();
  }
}
