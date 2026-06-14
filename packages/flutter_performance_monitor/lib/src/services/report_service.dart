import '../models/performance_event.dart';

/// Aggregates session metrics for report generation.
class ReportService {
  final List<PerformanceEvent> events = [];

  double? averageFps;
  int droppedFrames = 0;
  double? memoryPeak;
  String? currentScreen;
  final Map<String, int> rebuildCounts = {};
  final Map<String, List<int>> networkDurations = {};
  final Map<String, List<double>> screenFps = {};

  void ingest(PerformanceEvent event) {
    events.add(event);

    switch (event.type) {
      case 'frame':
        final fps = (event.data['fps'] as num?)?.toDouble();
        if (fps != null) {
          averageFps = averageFps == null
              ? fps
              : (averageFps! * 0.9 + fps * 0.1);
        }
        droppedFrames = event.data['dropped_frames'] as int? ?? droppedFrames;
        if (currentScreen != null && fps != null) {
          screenFps.putIfAbsent(currentScreen!, () => []).add(fps);
        }
      case 'rebuild':
        final widget = event.data['widget'] as String?;
        final rebuilds = event.data['rebuilds'] as int?;
        if (widget != null && rebuilds != null) {
          rebuildCounts[widget] = rebuilds;
        }
      case 'network':
        final url = event.data['url'] as String?;
        final duration = event.data['duration'] as int?;
        if (url != null && duration != null) {
          networkDurations.putIfAbsent(url, () => []).add(duration);
        }
      case 'navigation':
        if (event.data.containsKey('screen') &&
            event.data['event'] == 'enter') {
          currentScreen = event.data['screen'] as String?;
        }
      case 'memory':
        final mb = (event.data['memory_mb'] as num?)?.toDouble();
        if (mb != null) {
          memoryPeak = memoryPeak == null ? mb : (mb > memoryPeak! ? mb : memoryPeak);
        }
    }
  }

  Map<String, dynamic> toSummaryJson() => {
        'average_fps': averageFps?.round(),
        'dropped_frames': droppedFrames,
        'memory_peak': memoryPeak?.round(),
        'current_screen': currentScreen,
      };
}
