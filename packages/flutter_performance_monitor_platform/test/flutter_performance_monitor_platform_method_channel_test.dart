import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_performance_monitor_platform/flutter_performance_monitor_platform_method_channel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('flutter_performance_monitor_platform');
  final platform = MethodChannelFlutterPerformanceMonitorPlatform();

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'getMemoryMb') {
        return 128.0;
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('getMemoryMb returns value from platform channel', () async {
    expect(await platform.getMemoryMb(), 128.0);
  });
}
