import '../core/constants.dart';
import '../core/event_callback.dart';
import '../models/network_metric.dart';
import '../models/performance_event.dart';

/// Records HTTP request metrics from Dio or manual calls.
class NetworkCollector {
  NetworkCollector({required this.onEvent});

  final PerformanceEventCallback onEvent;

  void record({
    required String url,
    required int durationMs,
    int? statusCode,
  }) {
    final metric = NetworkMetric(
      url: url,
      durationMs: durationMs,
      statusCode: statusCode,
    );

    onEvent(
      PerformanceEvent(
        type: EventTypes.network,
        ts: DateTime.now().millisecondsSinceEpoch,
        data: metric.toJson(),
      ),
    );
  }
}
