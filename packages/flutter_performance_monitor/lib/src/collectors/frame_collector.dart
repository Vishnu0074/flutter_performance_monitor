import 'dart:ui';

import 'package:flutter/widgets.dart';

import '../core/constants.dart';
import '../core/event_callback.dart';
import '../models/frame_metric.dart';
import '../models/performance_event.dart';

/// Collects frame timing metrics via [WidgetsBinding.addTimingsCallback].
class FrameCollector {
  FrameCollector({required this.onEvent});

  final PerformanceEventCallback onEvent;

  final List<Duration> _recentFrameTimes = [];
  int _totalDroppedFrames = 0;
  bool _started = false;

  void start() {
    if (_started) return;
    _started = true;
    WidgetsBinding.instance.addTimingsCallback(_onTimings);
  }

  void stop() {
    if (!_started) return;
    _started = false;
    WidgetsBinding.instance.removeTimingsCallback(_onTimings);
  }

  void _onTimings(List<FrameTiming> timings) {
    for (final timing in timings) {
      final buildDuration = timing.buildDuration;
      final rasterDuration = timing.rasterDuration;
      final totalMs =
          (buildDuration + rasterDuration).inMicroseconds / 1000.0;

      _recentFrameTimes.add(buildDuration + rasterDuration);
      if (_recentFrameTimes.length > PerformanceDefaults.frameWindowSize) {
        _recentFrameTimes.removeAt(0);
      }

      if (totalMs > PerformanceDefaults.droppedFrameThresholdMs) {
        _totalDroppedFrames++;
      }

      final fps = _calculateFps();
      final metric = FrameMetric(
        fps: fps,
        frameTimeMs: totalMs,
        droppedFrames: _totalDroppedFrames,
      );

      onEvent(
        PerformanceEvent(
          type: EventTypes.frame,
          ts: DateTime.now().millisecondsSinceEpoch,
          data: metric.toJson(),
        ),
      );
    }
  }

  double _calculateFps() {
    if (_recentFrameTimes.isEmpty) return 0;
    final totalMicros = _recentFrameTimes.fold<int>(
      0,
      (sum, d) => sum + d.inMicroseconds,
    );
    final avgMs = totalMicros / _recentFrameTimes.length / 1000.0;
    if (avgMs <= 0) return 60;
    return (1000 / avgMs).clamp(0, 120);
  }
}
