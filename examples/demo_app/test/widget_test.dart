import 'package:flutter_test/flutter_test.dart';
import 'package:demo_app/main.dart';

void main() {
  testWidgets('Demo app smoke test', (tester) async {
    await tester.pumpWidget(const DemoApp());
    await tester.pump();
    expect(find.text('HomePage'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pump();
  });
}
