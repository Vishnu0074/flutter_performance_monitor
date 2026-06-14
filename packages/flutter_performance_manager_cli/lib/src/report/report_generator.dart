import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../session/session_store.dart';
import 'recommendation_engine.dart';

/// Writes report files to the output directory.
class ReportGenerator {
  ReportGenerator({
    required this.store,
    RecommendationEngine? engine,
  }) : engine = engine ?? RecommendationEngine();

  final SessionStore store;
  final RecommendationEngine engine;

  Future<void> generate({required String outputDir}) async {
    final dir = Directory(outputDir);
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }

    final recommendations = engine.analyze(store);

    await _writeJson(
      p.join(outputDir, 'summary.json'),
      {
        'average_fps': store.fps?.round(),
        'dropped_frames': store.droppedFrames,
        'memory_peak': store.memoryPeak?.round(),
        'current_screen': store.currentScreen,
      },
    );

    await _writeJson(
      p.join(outputDir, 'worst_widgets.json'),
      store.topRebuilds
          .map((e) => {'widget': e.key, 'rebuilds': e.value})
          .toList(),
    );

    await _writeJson(
      p.join(outputDir, 'frame_analysis.json'),
      _frameAnalysis(),
    );

    await _writeJson(
      p.join(outputDir, 'rebuild_analysis.json'),
      store.topRebuilds
          .map((e) => {'widget': e.key, 'rebuilds': e.value})
          .toList(),
    );

    await _writeJson(
      p.join(outputDir, 'network_analysis.json'),
      _networkAnalysis(),
    );

    await _writeJson(
      p.join(outputDir, 'memory_analysis.json'),
      {
        'peak_mb': store.memoryPeak?.round(),
        'samples': store.memorySamples,
        'sample_count': store.memorySamples.length,
      },
    );

    await File(p.join(outputDir, 'summary.md')).writeAsString(_summaryMd());
    await File(p.join(outputDir, 'recommendations.md'))
        .writeAsString(engine.toMarkdown(recommendations));
  }

  Map<String, dynamic> _frameAnalysis() {
    final screens = <String, dynamic>{};
    for (final entry in store.screenFps.entries) {
      if (entry.value.isEmpty) continue;
      final avg = entry.value.reduce((a, b) => a + b) / entry.value.length;
      final min = entry.value.reduce((a, b) => a < b ? a : b);
      screens[entry.key] = {
        'average_fps': avg.round(),
        'min_fps': min.round(),
      };
    }
    return {
      'average_fps': store.fps?.round(),
      'dropped_frames': store.droppedFrames,
      'screens': screens,
    };
  }

  Map<String, dynamic> _networkAnalysis() {
    final endpoints = <String, dynamic>{};
    for (final entry in store.networkDurations.entries) {
      if (entry.value.isEmpty) continue;
      final avg = entry.value.reduce((a, b) => a + b) / entry.value.length;
      final max = entry.value.reduce((a, b) => a > b ? a : b);
      endpoints[entry.key] = {
        'average_ms': avg.round(),
        'max_ms': max,
        'count': entry.value.length,
      };
    }
    return {'endpoints': endpoints};
  }

  String _summaryMd() {
    final buffer = StringBuffer('# Performance Summary\n\n');
    buffer.writeln('- **Average FPS:** ${store.fps?.round() ?? 'N/A'}');
    buffer.writeln('- **Dropped Frames:** ${store.droppedFrames}');
    buffer.writeln('- **Memory Peak:** ${store.memoryPeak?.round() ?? 'N/A'} MB');
    buffer.writeln('- **Current Screen:** ${store.currentScreen ?? 'N/A'}');
    buffer.writeln();
    buffer.writeln('## Top Rebuilds\n');
    for (final entry in store.topRebuilds) {
      buffer.writeln('- ${entry.key}: ${entry.value} rebuilds');
    }
    buffer.writeln();
    buffer.writeln('## Slow APIs\n');
    for (final entry in store.slowApis) {
      buffer.writeln(
        '- ${entry.key}: ${(entry.value / 1000).toStringAsFixed(1)}s avg',
      );
    }
    return buffer.toString();
  }

  Future<void> _writeJson(String path, Object data) async {
    const encoder = JsonEncoder.withIndent('  ');
    await File(path).writeAsString('${encoder.convert(data)}\n');
  }
}