import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_performance_monitor_platform_example/main.dart';

void main() {
  testWidgets('Platform example smoke test', (tester) async {
    await tester.pumpWidget(const PlatformExampleApp());
    expect(find.textContaining('Memory:'), findsOneWidget);
  });
}
