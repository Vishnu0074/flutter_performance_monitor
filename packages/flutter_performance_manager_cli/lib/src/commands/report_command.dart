import 'dart:io';

import 'package:path/path.dart' as p;

import '../report/report_generator.dart';
import '../session/session_store.dart';

class ReportCommand {
  ReportCommand({this.outputDir = 'reports', this.sessionPath = '.fperf/session.json'});

  final String outputDir;
  final String sessionPath;

  Future<int> execute() async {
    final file = File(sessionPath);
    if (!file.existsSync()) {
      stderr.writeln('No session found at $sessionPath. Run `fperf run` first.');
      return 1;
    }

    final store = SessionStore.fromJsonString(await file.readAsString());
    await ReportGenerator(store: store).generate(outputDir: outputDir);
    stdout.writeln('Reports written to ${p.normalize(outputDir)}/');
    return 0;
  }
}
