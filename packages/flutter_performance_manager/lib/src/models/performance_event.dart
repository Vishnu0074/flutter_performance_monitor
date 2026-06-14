import 'dart:convert';

/// A performance metric event streamed to the CLI.
class PerformanceEvent {
  const PerformanceEvent({
    required this.type,
    required this.ts,
    required this.data,
  });

  final String type;
  final int ts;
  final Map<String, dynamic> data;

  Map<String, dynamic> toJson() => {
        'type': type,
        'ts': ts,
        'data': data,
      };

  String toJsonString() => jsonEncode(toJson());

  factory PerformanceEvent.fromJson(Map<String, dynamic> json) {
    return PerformanceEvent(
      type: json['type'] as String,
      ts: json['ts'] as int,
      data: Map<String, dynamic>.from(json['data'] as Map),
    );
  }
}
