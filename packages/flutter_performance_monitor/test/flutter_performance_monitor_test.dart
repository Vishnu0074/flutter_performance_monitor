import 'package:flutter_performance_monitor/flutter_performance_monitor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('RebuildCollector records rebuild counts', () {
    RebuildCollector.instance.reset();
    var received = 0;

    RebuildCollector.instance.configure(
      onEvent: (_) => received++,
    );

    RebuildCollector.instance.record('StudentCard');
    RebuildCollector.instance.record('StudentCard');

    expect(RebuildCollector.instance.counts['StudentCard'], 2);
    expect(received, 2);
  });

  test('PerformanceEvent serializes to JSON', () {
    const event = PerformanceEvent(
      type: 'frame',
      ts: 1000,
      data: {'fps': 60.0},
    );

    final json = event.toJson();
    expect(json['type'], 'frame');
    expect(json['data']['fps'], 60.0);

    final restored = PerformanceEvent.fromJson(json);
    expect(restored.type, 'frame');
    expect(restored.ts, 1000);
  });

  test('ExportService exports worst widgets sorted', () {
    final report = ReportService();
    report.rebuildCounts['StudentCard'] = 2100;
    report.rebuildCounts['ProfileCard'] = 220;

    final export = ExportService();
    final worst = export.exportWorstWidgets(report);

    expect(worst.first['widget'], 'StudentCard');
    expect(worst.first['rebuilds'], 2100);
  });
}
