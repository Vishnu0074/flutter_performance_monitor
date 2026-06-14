/// Event type identifiers for WebSocket messages.
abstract final class EventTypes {
  static const frame = 'frame';
  static const rebuild = 'rebuild';
  static const network = 'network';
  static const navigation = 'navigation';
  static const memory = 'memory';
  static const snapshot = 'snapshot';
}

/// Default configuration values.
abstract final class PerformanceDefaults {
  static const port = 9876;
  static const memoryPollIntervalMs = 1000;
  static const frameWindowSize = 60;
  static const droppedFrameThresholdMs = 16.67;
  static const host = '127.0.0.1';
}
