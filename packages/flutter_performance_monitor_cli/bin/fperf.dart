import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:flutter_performance_monitor_cli/src/commands/report_command.dart';
import 'package:flutter_performance_monitor_cli/src/commands/run_command.dart';

Future<void> main(List<String> arguments) async {
  final runner = CommandRunner('fperf', 'Flutter Performance Monitor CLI')
    ..addCommand(RunCliCommand())
    ..addCommand(ReportCliCommand());

  try {
    await runner.run(arguments);
  } on UsageException catch (e) {
    stderr.writeln(e);
    exit(64);
  }
}

class RunCliCommand extends Command {
  RunCliCommand() {
    argParser
      ..addOption('port', defaultsTo: '9876', help: 'WebSocket port')
      ..addOption('host', defaultsTo: '127.0.0.1', help: 'WebSocket host')
      ..addOption('output', defaultsTo: 'reports', help: 'Report output directory');
  }

  @override
  String get name => 'run';

  @override
  String get description => 'Run a Flutter app with live performance monitoring';

  @override
  Future<void> run() async {
    final rest = argResults?.rest ?? [];
    final exitCode = await RunCommand(
      port: int.parse(argResults!['port'] as String),
      host: argResults!['host'] as String,
      reportOutput: argResults!['output'] as String,
    ).execute(rest);
    exit(exitCode);
  }
}

class ReportCliCommand extends Command {
  ReportCliCommand() {
    argParser.addOption('output', defaultsTo: 'reports', help: 'Report output directory');
  }

  @override
  String get name => 'report';

  @override
  String get description => 'Generate reports from the last monitoring session';

  @override
  Future<void> run() async {
    final exitCode = await ReportCommand(
      outputDir: argResults!['output'] as String,
    ).execute();
    exit(exitCode);
  }
}
