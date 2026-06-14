import 'report_service.dart';

/// Serializes report data to JSON-compatible maps.
class ExportService {
  Map<String, dynamic> exportSummary(ReportService report) =>
      report.toSummaryJson();

  List<Map<String, dynamic>> exportWorstWidgets(ReportService report) {
    final entries = report.rebuildCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return entries
        .take(10)
        .map((e) => {'widget': e.key, 'rebuilds': e.value})
        .toList();
  }

  Map<String, dynamic> exportFrameAnalysis(ReportService report) {
    final screenStats = <String, dynamic>{};
    for (final entry in report.screenFps.entries) {
      final fpsList = entry.value;
      if (fpsList.isEmpty) continue;
      final avg = fpsList.reduce((a, b) => a + b) / fpsList.length;
      final min = fpsList.reduce((a, b) => a < b ? a : b);
      screenStats[entry.key] = {
        'average_fps': avg.round(),
        'min_fps': min.round(),
      };
    }

    return {
      'average_fps': report.averageFps?.round(),
      'dropped_frames': report.droppedFrames,
      'screens': screenStats,
    };
  }

  List<Map<String, dynamic>> exportRebuildAnalysis(ReportService report) =>
      exportWorstWidgets(report);

  Map<String, dynamic> exportNetworkAnalysis(ReportService report) {
    final endpoints = <String, dynamic>{};
    for (final entry in report.networkDurations.entries) {
      final durations = entry.value;
      if (durations.isEmpty) continue;
      final avg = durations.reduce((a, b) => a + b) / durations.length;
      final max = durations.reduce((a, b) => a > b ? a : b);
      endpoints[entry.key] = {
        'average_ms': avg.round(),
        'max_ms': max,
        'count': durations.length,
      };
    }
    return {'endpoints': endpoints};
  }

  Map<String, dynamic> exportMemoryAnalysis(ReportService report) {
    final samples = report.events
        .where((e) => e.type == 'memory')
        .map((e) => (e.data['memory_mb'] as num?)?.toDouble())
        .whereType<double>()
        .toList();

    return {
      'peak_mb': report.memoryPeak?.round(),
      'samples': samples.map((s) => s.round()).toList(),
      'sample_count': samples.length,
    };
  }
}
