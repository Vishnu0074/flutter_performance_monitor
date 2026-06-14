import '../core/constants.dart';
import '../core/event_callback.dart';
import '../models/performance_event.dart';
import '../models/rebuild_metric.dart';

/// Tracks widget rebuild counts by name.
class RebuildCollector {
  RebuildCollector._();

  static final RebuildCollector instance = RebuildCollector._();

  PerformanceEventCallback? _onEvent;
  final Map<String, int> _counts = {};

  void configure({required PerformanceEventCallback onEvent}) {
    _onEvent = onEvent;
  }

  void record(String widgetName) {
    final count = (_counts[widgetName] ?? 0) + 1;
    _counts[widgetName] = count;

    _onEvent?.call(
      PerformanceEvent(
        type: EventTypes.rebuild,
        ts: DateTime.now().millisecondsSinceEpoch,
        data: RebuildMetric(widget: widgetName, rebuilds: count).toJson(),
      ),
    );
  }

  Map<String, int> get counts => Map.unmodifiable(_counts);

  void reset() => _counts.clear();
}
