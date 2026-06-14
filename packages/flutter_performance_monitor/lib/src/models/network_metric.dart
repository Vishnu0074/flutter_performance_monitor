class NetworkMetric {
  const NetworkMetric({
    required this.url,
    required this.durationMs,
    this.statusCode,
  });

  final String url;
  final int durationMs;
  final int? statusCode;

  Map<String, dynamic> toJson() => {
        'url': url,
        'duration': durationMs,
        if (statusCode != null) 'status_code': statusCode,
      };
}
