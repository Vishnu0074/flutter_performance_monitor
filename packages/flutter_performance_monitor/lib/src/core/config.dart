import 'constants.dart';

/// Configuration for [PerformanceMonitor].
class PerformanceConfig {
  const PerformanceConfig({
    this.enableFrameTracking = true,
    this.enableRebuildTracking = true,
    this.enableNavigationTracking = true,
    this.enableNetworkTracking = true,
    this.enableMemoryTracking = true,
    this.port = PerformanceDefaults.port,
    this.memoryPollIntervalMs = PerformanceDefaults.memoryPollIntervalMs,
    this.host = PerformanceDefaults.host,
  });

  final bool enableFrameTracking;
  final bool enableRebuildTracking;
  final bool enableNavigationTracking;
  final bool enableNetworkTracking;
  final bool enableMemoryTracking;
  final int port;
  final int memoryPollIntervalMs;
  final String host;

  /// Reads config from dart-define environment variables.
  factory PerformanceConfig.fromEnvironment() {
    const enabled = bool.fromEnvironment('FPERF_ENABLED', defaultValue: false);
    const port = int.fromEnvironment(
      'FPERF_PORT',
      defaultValue: PerformanceDefaults.port,
    );

    return PerformanceConfig(
      enableFrameTracking: enabled,
      enableRebuildTracking: enabled,
      enableNavigationTracking: enabled,
      enableNetworkTracking: enabled,
      enableMemoryTracking: enabled,
      port: port,
    );
  }
}
