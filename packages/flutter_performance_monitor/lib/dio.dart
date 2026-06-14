import 'package:dio/dio.dart';

import 'src/collectors/network_collector.dart';
import 'src/core/monitor.dart';

/// Dio interceptor that records request duration to the performance monitor.
class PerformanceInterceptor extends Interceptor {
  PerformanceInterceptor({NetworkCollector? collector})
      : _collector = collector ?? PerformanceMonitor.networkCollector;

  final NetworkCollector? _collector;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra['_fperf_start'] = DateTime.now().millisecondsSinceEpoch;
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    _record(response.requestOptions, response.statusCode);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _record(err.requestOptions, err.response?.statusCode);
    handler.next(err);
  }

  void _record(RequestOptions options, int? statusCode) {
    final collector = _collector;
    if (collector == null) return;

    final start = options.extra['_fperf_start'] as int?;
    if (start == null) return;

    final duration = DateTime.now().millisecondsSinceEpoch - start;
    collector.record(
      url: options.uri.path,
      durationMs: duration,
      statusCode: statusCode,
    );
  }
}
