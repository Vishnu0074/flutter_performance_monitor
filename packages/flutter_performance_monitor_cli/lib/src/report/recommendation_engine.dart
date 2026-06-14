import '../session/session_store.dart';

/// Rule-based performance recommendations.
class RecommendationEngine {
  List<Recommendation> analyze(SessionStore store) {
    final recommendations = <Recommendation>[];

    for (final entry in store.rebuildCounts.entries) {
      if (entry.value > 500) {
        recommendations.add(
          Recommendation(
            title: entry.key,
            issue: '${entry.key} rebuilt ${entry.value} times.',
            suggestions: const [
              'Add const constructor',
              'Use Selector',
              'Use ValueListenableBuilder',
            ],
          ),
        );
      }
    }

    for (final entry in store.screenFps.entries) {
      if (entry.value.isEmpty) continue;
      final avg = entry.value.reduce((a, b) => a + b) / entry.value.length;
      if (avg < 50) {
        recommendations.add(
          Recommendation(
            title: entry.key,
            issue: 'Average FPS dropped to ${avg.round()} on ${entry.key}.',
            suggestions: const [
              'Optimize ListView rendering',
              'Add RepaintBoundary around expensive widgets',
            ],
          ),
        );
      }
    }

    for (final entry in store.networkDurations.entries) {
      if (entry.value.isEmpty) continue;
      final avg = entry.value.reduce((a, b) => a + b) / entry.value.length;
      if (avg > 1000) {
        recommendations.add(
          Recommendation(
            title: entry.key,
            issue: '${entry.key} API average response ${(avg / 1000).toStringAsFixed(1)}s.',
            suggestions: const [
              'Add response caching',
              'Implement pagination',
              'Consider request debouncing',
            ],
          ),
        );
      }
    }

    if (store.memorySamples.length >= 2) {
      final baseline = (store.memorySamples.first['memory_mb'] as num).toDouble();
      final peak = store.memoryPeak ?? baseline;
      if (baseline > 0 && (peak - baseline) / baseline > 0.3) {
        recommendations.add(
          Recommendation(
            title: 'Memory',
            issue:
                'Memory spiked from ${baseline.round()}MB to ${peak.round()}MB (+${(((peak - baseline) / baseline) * 100).round()}%).',
            suggestions: const [
              'Check for undisposed controllers',
              'Verify StreamSubscription cancellation',
              'Review image cache size',
            ],
          ),
        );
      }
    }

    return recommendations;
  }

  String toMarkdown(List<Recommendation> recommendations) {
    if (recommendations.isEmpty) {
      return '# Recommendations\n\nNo performance issues detected.\n';
    }

    final buffer = StringBuffer('# Recommendations\n\n');
    for (var i = 0; i < recommendations.length; i++) {
      final rec = recommendations[i];
      buffer.writeln('## ${i + 1}. ${rec.title}\n');
      buffer.writeln('${rec.issue}\n');
      buffer.writeln('Recommendation:\n');
      for (final suggestion in rec.suggestions) {
        buffer.writeln('- $suggestion');
      }
      buffer.writeln();
    }
    return buffer.toString();
  }
}

class Recommendation {
  const Recommendation({
    required this.title,
    required this.issue,
    required this.suggestions,
  });

  final String title;
  final String issue;
  final List<String> suggestions;
}
