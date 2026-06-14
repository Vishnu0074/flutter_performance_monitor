import 'dart:async';
import 'dart:io';

import 'package:flutter_performance_monitor_platform/flutter_performance_monitor_platform.dart';

import '../core/constants.dart';
import '../core/event_callback.dart';
import '../models/memory_metric.dart';
import '../models/performance_event.dart';

/// Polls memory usage at a fixed interval.
class MemoryCollector {
  MemoryCollector({
    required this.onEvent,
    this.pollIntervalMs = PerformanceDefaults.memoryPollIntervalMs,
  });

  final PerformanceEventCallback onEvent;
  final int pollIntervalMs;

  Timer? _timer;

  void start() {
    _timer?.cancel();
    _timer = Timer.periodic(
      Duration(milliseconds: pollIntervalMs),
      (_) => _sample(),
    );
    _sample();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _sample() async {
    final memoryMb = await _readMemoryMb();
    if (memoryMb == null) return;

    onEvent(
      PerformanceEvent(
        type: EventTypes.memory,
        ts: DateTime.now().millisecondsSinceEpoch,
        data: MemoryMetric(memoryMb: memoryMb).toJson(),
      ),
    );
  }

  Future<double?> _readMemoryMb() async {
    final platformMb =
        await FlutterPerformanceMonitorPlatform.instance.getMemoryMb();
    if (platformMb != null) return platformMb;

    try {
      final rss = ProcessInfo.currentRss;
      return rss / (1024 * 1024);
    } catch (_) {
      return null;
    }
  }
}
