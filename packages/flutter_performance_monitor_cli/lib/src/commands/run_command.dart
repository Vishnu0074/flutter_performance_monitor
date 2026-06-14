import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../client/websocket_client.dart';
import '../dashboard/terminal_dashboard.dart';
import '../session/session_store.dart';
import 'report_command.dart';

class RunCommand {
  RunCommand({
    this.port = 9876,
    this.host = '127.0.0.1',
    this.reportOutput = 'reports',
  });

  final int port;
  final String host;
  final String reportOutput;

  Future<int> execute(List<String> flutterArgs) async {
    final store = SessionStore();
    final client = WebSocketClient(host: host, port: port, store: store);
    final dashboard = TerminalDashboard(store: store);

    final process = await Process.start(
      'flutter',
      [
        'run',
        '--dart-define=FPERF_ENABLED=true',
        '--dart-define=FPERF_PORT=$port',
        ...flutterArgs,
      ],
      runInShell: true,
    );

    Timer? dashboardTimer;
    var connected = false;
    StreamSubscription<List<int>>? stdoutSub;
    StreamSubscription<List<int>>? stderrSub;

    Future<void> tryConnect() async {
      if (connected) return;
      try {
        await client.connect(maxRetries: 60);
        connected = true;
        await stdoutSub?.cancel();
        await stderrSub?.cancel();
        stdoutSub = process.stdout.listen((_) {});
        stderrSub = process.stderr.listen((data) {
          stderr.add(data);
        });
        dashboardTimer = Timer.periodic(
          const Duration(milliseconds: 250),
          (_) => dashboard.render(),
        );
      } catch (_) {
        // App may not be ready yet; retry while process runs.
      }
    }

    stdoutSub = process.stdout.listen(stdout.add);
    stderrSub = process.stderr.listen(stderr.add);

    final connectTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => tryConnect(),
    );
    await tryConnect();

    final exitCode = await process.exitCode;

    connectTimer.cancel();
    dashboardTimer?.cancel();
    await stdoutSub?.cancel();
    await stderrSub?.cancel();
    await client.disconnect();

    await _saveSession(store);
    await ReportCommand(outputDir: reportOutput).execute();

    return exitCode;
  }

  Future<void> _saveSession(SessionStore store) async {
    final dir = Directory('.fperf');
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    await File(p.join('.fperf', 'session.json'))
        .writeAsString(store.toJsonString());
  }
}
