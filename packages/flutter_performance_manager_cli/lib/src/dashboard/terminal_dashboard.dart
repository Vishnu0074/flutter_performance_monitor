import '../session/session_store.dart';

/// Renders a live terminal dashboard with ANSI escape codes.
class TerminalDashboard {
  TerminalDashboard({required this.store});

  final SessionStore store;

  static const _clear = '\x1B[2J\x1B[H';

  void render() {
    final buffer = StringBuffer();
    buffer.writeln('══════════════════════════════');
    buffer.writeln('FLUTTER PERFORMANCE MONITOR');
    buffer.writeln('══════════════════════════════');
    buffer.writeln();
    buffer.writeln('FPS               ${store.fps?.round() ?? '-'}');
    buffer.writeln(
      'Memory            ${store.memoryMb != null ? '${store.memoryMb!.round()}MB' : '-'}',
    );
    buffer.writeln();
    buffer.writeln('Current Screen');
    buffer.writeln(store.currentScreen ?? '-');
    buffer.writeln();
    buffer.writeln('Top Rebuilds');
    buffer.writeln();
    final rebuilds = store.topRebuilds;
    if (rebuilds.isEmpty) {
      buffer.writeln('(none yet)');
    } else {
      for (final entry in rebuilds) {
        buffer.writeln('${entry.key.padRight(18)}${entry.value}');
      }
    }
    buffer.writeln();
    buffer.writeln('Slow APIs');
    buffer.writeln();
    final apis = store.slowApis;
    if (apis.isEmpty) {
      buffer.writeln('(none yet)');
    } else {
      for (final entry in apis) {
        final seconds = entry.value / 1000;
        buffer.writeln('${entry.key.padRight(18)}${seconds.toStringAsFixed(1)}s');
      }
    }
    buffer.writeln();
    buffer.writeln('Dropped Frames');
    buffer.writeln();
    buffer.writeln('${store.droppedFrames}');
    buffer.writeln();
    buffer.writeln('══════════════════════════════');

    // ignore: avoid_print
    print('$_clear${buffer.toString()}');
  }
}
