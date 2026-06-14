# flutter_performance_monitor

Real-time Flutter performance monitoring with live terminal dashboard and post-run analysis reports. Streams FPS, memory, widget rebuilds, navigation, and network metrics over WebSocket to a CLI dashboard.

## Features

- Real-time FPS monitoring
- Frame timing analysis
- Memory usage tracking
- Widget rebuild tracking
- Navigation analytics
- Network performance monitoring
- Live terminal dashboard
- JSON and Markdown reports
- Automated performance recommendations
- Zero overhead when disabled

## Supported Platforms

| Platform | Supported |
|-----------|-----------|
| Android | ✅ |
| iOS | ✅ |
| macOS | ✅ |
| Windows | ✅ |
| Linux | ✅ |
| Web | ❌ |

Web is currently not supported because the package relies on native memory APIs and a local WebSocket server.

## Architecture

```
┌─────────────────────────────────────────────────────┐
│  Flutter App (this package)                         │
│                                                     │
│  PerformanceMonitor (singleton orchestrator)        │
│   ├── FrameCollector      ← WidgetsBinding timings  │
│   ├── MemoryCollector     ← Platform channel + RSS  │
│   ├── NetworkCollector    ← Dio Interceptor / manual│
│   ├── PerformanceNavigatorObserver  ← Navigator     │
│   ├── RebuildCollector    ← TrackRebuild wrapper    │
│   └── SocketService       ← shelf WebSocket server  │
│                              └── ws://host:port      │
└──────────────────────┬──────────────────────────────┘
                       │ WebSocket (JSON events)
                       ▼
┌─────────────────────────────────────────────────────┐
│  fperf CLI (flutter_performance_monitor_cli)        │
│   ├── WebSocketClient   ← connects to server        │
│   ├── SessionStore      ← aggregates all events     │
│   ├── TerminalDashboard ← live ANSI dashboard       │
│   ├── ReportGenerator   ← JSON + Markdown reports   │
│   └── RecommendationEngine ← rule-based diagnostics │
└─────────────────────────────────────────────────────┘
```

## Running the Example

Clone the repository and run:

```bash
cd example
flutter pub get
flutter run
```

To view live performance metrics:

```bash
fperf run
```

The example demonstrates:

- Frame tracking
- Memory tracking
- Widget rebuild tracking
- Navigation tracking
- Network tracking setup

## Quick Start

### Install CLI

```bash
dart pub global activate flutter_performance_monitor_cli
```

### Add Package

```yaml
dependencies:
  flutter_performance_monitor: ^1.0.0
```

### Initialize

```dart
await PerformanceMonitor.initialize();
```

### Run Monitoring

```bash
fperf run
```

Reports will be generated automatically after the session ends.

## Getting Started

### 1. Add dependency

```yaml
dependencies:
  flutter_performance_monitor: ^1.0.0
```

### 2. Initialize before `runApp`

```dart
import 'package:flutter_performance_monitor/flutter_performance_monitor.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PerformanceMonitor.initialize();
  runApp(const MyApp());
}
```

By default, reads `FPERF_ENABLED` and `FPERF_PORT` from `--dart-define`. All tracking is off unless `FPERF_ENABLED=true`. The CLI injects these automatically.

You can also configure explicitly:

```dart
await PerformanceMonitor.initialize(
  const PerformanceConfig(
    enableFrameTracking: true,
    enableRebuildTracking: true,
    enableNavigationTracking: true,
    enableNetworkTracking: true,
    enableMemoryTracking: true,
    port: 9876,
  ),
);
```

### 3. Shutdown when done

```dart
await PerformanceMonitor.shutdown();
```

## Recommended Usage

For accurate performance measurements, run Flutter in Profile mode.

```bash
flutter run --profile
```

Debug mode introduces additional overhead and should not be used for benchmarking.

## Collectors

### Frame Tracking

Uses `WidgetsBinding.addTimingsCallback` to capture per-frame build + raster durations. Maintains a sliding window of 60 frames. Frames exceeding 16.67ms are counted as dropped.

**Event type:** `frame` → `FrameMetric { fps, frame_time, dropped_frames }`

Calculates FPS as `1000 / avgFrameTimeMs`, clamped to 0–120.

```dart
// Enabled automatically when enableFrameTracking: true
```

### Memory Tracking

Polls memory usage every `memoryPollIntervalMs` (default 1s). First tries the platform plugin (`flutter_performance_monitor_platform`) for native memory APIs, then falls back to Dart's `ProcessInfo.currentRss`.

**Platform sources:**
- **Android:** `Debug.MemoryInfo.totalPss` (KB → MB)
- **iOS/macOS:** Mach `task_info` resident_size (bytes → MB)
- **Windows/Linux:** Falls back to Dart RSS

**Event type:** `memory` → `MemoryMetric { memory_mb }`

```dart
// Enabled automatically when enableMemoryTracking: true
```

### Widget Rebuild Tracking

Singleton `RebuildCollector` tracks rebuild count per widget name. Wrap any widget with `TrackRebuild`:

```dart
TrackRebuild(
  name: 'StudentCard',
  child: StudentCard(),
)
```

Each rebuild calls `RebuildCollector.instance.record(widget.name)`, emitting a rebuild event with the updated count.

**Event type:** `rebuild` → `RebuildMetric { widget, rebuilds }`

```dart
// Access counts at any time:
RebuildCollector.instance.counts  // Map<String, int>
RebuildCollector.instance.reset()
```

### Navigation Tracking

`PerformanceNavigatorObserver` extends `NavigatorObserver` to track route transitions and time-per-screen. Emits a "leave" event with duration for the prior screen, then an "enter" event for the new screen.

```dart
MaterialApp(
  navigatorObservers: [
    PerformanceMonitor.navigatorObserver!,
  ],
)
```

Route names come from `route.settings.name`, falling back to `route.settings.arguments.toString()`.

**Event type:** `navigation` → `ScreenMetric { screen, time_spent }` (leave) / `{ screen, event: 'enter' }` (enter)

### Network Tracking

Use the provided Dio interceptor or call `NetworkCollector.record()` manually.

**With Dio:**

```dart
import 'package:flutter_performance_monitor/dio.dart';

final dio = Dio();
dio.interceptors.add(PerformanceInterceptor());
```

The interceptor stamps a start timestamp on each request, then records duration + status code on response/error.

**Manual:**

```dart
PerformanceMonitor.networkCollector?.record(
  url: '/api/users',
  durationMs: 342,
  statusCode: 200,
);
```

**Event type:** `network` → `NetworkMetric { url, duration, status_code }`

## Services

### SocketService

WebSocket server built on `shelf` + `shelf_web_socket`. Started automatically by `PerformanceMonitor.initialize()`. Maintains a set of connected CLI clients and broadcasts every `PerformanceEvent` as JSON.

### ReportService

In-memory aggregator that processes incoming events. Computes:
- **Exponential moving average FPS** (`avg = avg * 0.9 + fps * 0.1`)
- Dropped frame count
- Memory peak
- Per-screen FPS lists
- Per-endpoint network durations
- Widget rebuild counts

### ExportService

Formats `ReportService` data into JSON-compatible maps:
- `exportSummary` — average FPS, dropped frames, memory peak, current screen
- `exportWorstWidgets` — top 10 widgets by rebuild count
- `exportFrameAnalysis` — per-screen avg/min FPS
- `exportNetworkAnalysis` — per-endpoint avg/max ms + call count
- `exportMemoryAnalysis` — peak MB, all samples, sample count

## Models

| Class | Fields | Event Type |
|-------|--------|------------|
| `PerformanceEvent` | `type`, `ts` (epoch ms), `data` (Map) | — |
| `FrameMetric` | `fps`, `frameTimeMs`, `droppedFrames` | `frame` |
| `MemoryMetric` | `memoryMb` | `memory` |
| `NetworkMetric` | `url`, `durationMs`, `statusCode?` | `network` |
| `RebuildMetric` | `widget`, `rebuilds` | `rebuild` |
| `ScreenMetric` | `screen`, `timeSpentSeconds` | `navigation` |

All models implement `toJson()`. `PerformanceEvent` additionally provides `toJsonString()`, `fromJson()`.

## Configuration

### PerformanceConfig

| Field | Default | Description |
|-------|---------|-------------|
| `enableFrameTracking` | `true` | Track FPS / dropped frames |
| `enableRebuildTracking` | `true` | Track widget rebuild counts |
| `enableNavigationTracking` | `true` | Track route changes |
| `enableNetworkTracking` | `true` | Track HTTP request metrics |
| `enableMemoryTracking` | `true` | Poll memory usage |
| `port` | `9876` | WebSocket server port |
| `host` | `'127.0.0.1'` | WebSocket server host |
| `memoryPollIntervalMs` | `1000` | Memory sample interval |

### Environment-based config

`PerformanceConfig.fromEnvironment()` reads:

```bash
--dart-define=FPERF_ENABLED=true
--dart-define=FPERF_PORT=9876
```

When `FPERF_ENABLED=true`, all five tracking types are enabled. When `false` (default), the monitor returns early with zero overhead — safe to include in production builds.

## CLI Integration

Install the CLI tool:

```bash
dart pub global activate flutter_performance_monitor_cli
```

Run your app with live monitoring:

```bash
fperf run
```

This launches `flutter run` with `FPERF_ENABLED=true` injected, connects to the WebSocket, and renders a live terminal dashboard. After the app exits, it generates reports.

Generate reports from a saved session:

```bash
fperf report
```

## Reports

The CLI generates these files in the `reports/` directory:

| File | Contents |
|------|----------|
| `summary.json` | Average FPS, dropped frames, memory peak |
| `summary.md` | Markdown-formatted summary |
| `worst_widgets.json` | Top 10 widgets by rebuild count |
| `frame_analysis.json` | Per-screen average and min FPS |
| `rebuild_analysis.json` | Widget rebuild breakdown |
| `network_analysis.json` | Per-endpoint avg/max latency and call count |
| `memory_analysis.json` | Peak MB and all memory samples |
| `recommendations.md` | Actionable performance suggestions |

### Recommendation Engine Rules

1. **High rebuild count** (>500) — suggests `const` constructors, `Selector`, `ValueListenableBuilder`
2. **Low FPS** (<50 avg on a screen) — suggests `ListView.builder`, `RepaintBoundary`, shader warm-up
3. **Slow API** (>1000ms avg) — suggests caching, pagination, debouncing
4. **Memory spike** (>30% increase from baseline) — suggests checking undisposed controllers, `StreamSubscription`, image cache

## Full Example

```dart
import 'package:flutter/material.dart';
import 'package:flutter_performance_monitor/flutter_performance_monitor.dart';
import 'package:flutter_performance_monitor/dio.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PerformanceMonitor.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorObservers: [
        if (PerformanceMonitor.navigatorObserver != null)
          PerformanceMonitor.navigatorObserver!,
      ],
      home: TrackRebuild(
        name: 'HomeScreen',
        child: const HomeScreen(),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Performance Demo')),
      body: TrackRebuild(
        name: 'StudentList',
        child: const StudentList(),
      ),
    );
  }
}
```

## Platform Package

Memory retrieval delegates to `flutter_performance_monitor_platform`, a federated Flutter plugin. It implements `getMemoryMb()` via:

- **Android:** `Debug.MemoryInfo.totalPss` (Kotlin)
- **iOS:** Mach `task_info` resident_size (Swift)
- **macOS:** Falls back to Dart `ProcessInfo` (Swift plugin returns nil)
- **Windows:** Falls back to Dart `ProcessInfo` (C++ plugin returns null)
- **Linux:** Falls back to Dart `ProcessInfo` (C plugin returns null)

## Performance Overhead

When disabled:

- No collectors are started
- No WebSocket server is created
- No memory polling occurs
- No frame callbacks are registered

When enabled:

- Frame tracking uses Flutter timing callbacks
- Memory tracking samples once per second by default
- Rebuild tracking only affects widgets wrapped with TrackRebuild

The package is intended for development and profiling workflows.

## License

MIT
