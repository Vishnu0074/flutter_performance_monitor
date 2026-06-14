import 'package:flutter/widgets.dart';

import '../collectors/frame_collector.dart';
import '../collectors/memory_collector.dart';
import '../collectors/navigation_collector.dart';
import '../collectors/network_collector.dart';
import '../collectors/rebuild_collector.dart';
import '../models/performance_event.dart';
import '../services/socket_service.dart';
import 'config.dart';

/// Central orchestrator for all performance collectors.
class PerformanceMonitor {
  PerformanceMonitor._();

  static final PerformanceMonitor instance = PerformanceMonitor._();

  PerformanceConfig? _config;
  SocketService? _socketService;
  FrameCollector? _frameCollector;
  MemoryCollector? _memoryCollector;
  NetworkCollector? _networkCollector;
  PerformanceNavigatorObserver? _navigatorObserver;

  bool get isInitialized => _config != null;

  /// Initializes monitoring. Call before [runApp].
  static Future<void> initialize([PerformanceConfig? config]) async {
    await instance._initialize(config ?? PerformanceConfig.fromEnvironment());
  }

  /// Shuts down all collectors and the WebSocket server.
  static Future<void> shutdown() async {
    await instance._shutdown();
  }

  /// Returns a navigator observer for screen tracking.
  static PerformanceNavigatorObserver? get navigatorObserver =>
      instance._navigatorObserver;

  /// Returns the network collector for manual or Dio integration.
  static NetworkCollector? get networkCollector => instance._networkCollector;

  Future<void> _initialize(PerformanceConfig config) async {
    if (_config != null) return;

    const enabled = bool.fromEnvironment('FPERF_ENABLED', defaultValue: false);
    final shouldRun = enabled ||
        config.enableFrameTracking ||
        config.enableRebuildTracking ||
        config.enableNavigationTracking ||
        config.enableNetworkTracking ||
        config.enableMemoryTracking;

    if (!shouldRun) return;

    _config = config;
    WidgetsFlutterBinding.ensureInitialized();

    _socketService = SocketService(host: config.host, port: config.port);
    await _socketService!.start();

    void emit(PerformanceEvent event) => _socketService!.broadcast(event);

    if (config.enableFrameTracking) {
      _frameCollector = FrameCollector(onEvent: emit)..start();
    }

    if (config.enableRebuildTracking) {
      RebuildCollector.instance.configure(onEvent: emit);
    }

    if (config.enableNavigationTracking) {
      _navigatorObserver = PerformanceNavigatorObserver(onEvent: emit);
    }

    if (config.enableNetworkTracking) {
      _networkCollector = NetworkCollector(onEvent: emit);
    }

    if (config.enableMemoryTracking) {
      _memoryCollector = MemoryCollector(
        onEvent: emit,
        pollIntervalMs: config.memoryPollIntervalMs,
      )..start();
    }
  }

  Future<void> _shutdown() async {
    _frameCollector?.stop();
    _memoryCollector?.stop();
    await _socketService?.stop();

    _frameCollector = null;
    _memoryCollector = null;
    _networkCollector = null;
    _navigatorObserver = null;
    _socketService = null;
    _config = null;
  }
}
