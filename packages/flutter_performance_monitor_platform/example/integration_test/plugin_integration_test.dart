import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_performance_monitor_platform/flutter_performance_monitor_platform.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('getMemoryMb integration test', (tester) async {
    final memory = await FlutterPerformanceMonitorPlatform.instance.getMemoryMb();
    expect(memory, anyOf(isNull, isA<double>()));
  });
}
