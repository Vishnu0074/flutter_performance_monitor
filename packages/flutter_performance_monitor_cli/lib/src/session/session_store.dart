import 'dart:convert';

/// Aggregates performance events from the WebSocket stream.
class SessionStore {
  double? fps;
  double? memoryMb;
  String? currentScreen;
  int droppedFrames = 0;
  final Map<String, int> rebuildCounts = {};
  final Map<String, List<int>> networkDurations = {};
  final Map<String, List<double>> screenFps = {};
  final List<Map<String, dynamic>> memorySamples = [];
  final List<Map<String, dynamic>> allEvents = [];

  void ingest(Map<String, dynamic> event) {
    allEvents.add(event);
    final type = event['type'] as String?;
    final data = event['data'] as Map<String, dynamic>?;
    if (type == null || data == null) return;

    switch (type) {
      case 'frame':
        fps = (data['fps'] as num?)?.toDouble();
        droppedFrames = data['dropped_frames'] as int? ?? droppedFrames;
        if (currentScreen != null && fps != null) {
          screenFps.putIfAbsent(currentScreen!, () => []).add(fps!);
        }
      case 'rebuild':
        final widget = data['widget'] as String?;
        final rebuilds = data['rebuilds'] as int?;
        if (widget != null && rebuilds != null) {
          rebuildCounts[widget] = rebuilds;
        }
      case 'network':
        final url = data['url'] as String?;
        final duration = data['duration'] as int?;
        if (url != null && duration != null) {
          networkDurations.putIfAbsent(url, () => []).add(duration);
        }
      case 'navigation':
        if (data['event'] == 'enter') {
          currentScreen = data['screen'] as String?;
        }
      case 'memory':
        final mb = (data['memory_mb'] as num?)?.toDouble();
        if (mb != null) {
          memoryMb = mb;
          memorySamples.add({'ts': event['ts'], 'memory_mb': mb});
        }
    }
  }

  List<MapEntry<String, int>> get topRebuilds {
    final entries = rebuildCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries.take(5).toList();
  }

  List<MapEntry<String, double>> get slowApis {
    final averages = <String, double>{};
    for (final entry in networkDurations.entries) {
      final list = entry.value;
      if (list.isEmpty) continue;
      averages[entry.key] = list.reduce((a, b) => a + b) / list.length;
    }
    final entries = averages.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries.take(5).toList();
  }

  double? get memoryPeak {
    if (memorySamples.isEmpty) return memoryMb;
    return memorySamples
        .map((s) => (s['memory_mb'] as num).toDouble())
        .reduce((a, b) => a > b ? a : b);
  }

  Map<String, dynamic> toJson() => {
        'fps': fps,
        'memory_mb': memoryMb,
        'memory_peak': memoryPeak,
        'current_screen': currentScreen,
        'dropped_frames': droppedFrames,
        'rebuild_counts': rebuildCounts,
        'network_durations': networkDurations,
        'screen_fps': screenFps.map(
          (k, v) => MapEntry(k, v.map((f) => f.round()).toList()),
        ),
        'memory_samples': memorySamples,
        'events': allEvents,
      };

  static SessionStore fromJson(Map<String, dynamic> json) {
    final store = SessionStore();
    store.fps = (json['fps'] as num?)?.toDouble();
    store.memoryMb = (json['memory_mb'] as num?)?.toDouble();
    store.currentScreen = json['current_screen'] as String?;
    store.droppedFrames = json['dropped_frames'] as int? ?? 0;

    final rebuilds = json['rebuild_counts'] as Map<String, dynamic>?;
    if (rebuilds != null) {
      store.rebuildCounts.addAll(
        rebuilds.map((k, v) => MapEntry(k, v as int)),
      );
    }

    final network = json['network_durations'] as Map<String, dynamic>?;
    if (network != null) {
      for (final entry in network.entries) {
        store.networkDurations[entry.key] =
            (entry.value as List).cast<int>();
      }
    }

    final screenFps = json['screen_fps'] as Map<String, dynamic>?;
    if (screenFps != null) {
      for (final entry in screenFps.entries) {
        store.screenFps[entry.key] =
            (entry.value as List).map((e) => (e as num).toDouble()).toList();
      }
    }

    final samples = json['memory_samples'] as List<dynamic>?;
    if (samples != null) {
      store.memorySamples.addAll(
        samples.cast<Map<String, dynamic>>(),
      );
    }

    final events = json['events'] as List<dynamic>?;
    if (events != null) {
      store.allEvents.addAll(events.cast<Map<String, dynamic>>());
    }

    return store;
  }

  String toJsonString() => jsonEncode(toJson());

  static SessionStore fromJsonString(String source) =>
      fromJson(jsonDecode(source) as Map<String, dynamic>);
}
