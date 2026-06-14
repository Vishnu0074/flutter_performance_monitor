import 'dart:async';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_web_socket/shelf_web_socket.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../models/performance_event.dart';

/// WebSocket server that broadcasts performance events to CLI clients.
class SocketService {
  SocketService({required this.host, required this.port});

  final String host;
  final int port;

  HttpServer? _server;
  final Set<WebSocketChannel> _clients = {};

  Future<void> start() async {
    if (_server != null) return;

    final handler = Pipeline()
        .addMiddleware(logRequests())
        .addHandler(
          webSocketHandler((WebSocketChannel channel) {
            _clients.add(channel);
            channel.stream.listen(
              (_) {},
              onDone: () => _clients.remove(channel),
              onError: (_) => _clients.remove(channel),
            );
          }),
        );

    _server = await shelf_io.serve(handler, host, port);
  }

  Future<void> stop() async {
    for (final client in _clients.toList()) {
      await client.sink.close();
    }
    _clients.clear();
    await _server?.close(force: true);
    _server = null;
  }

  void broadcast(PerformanceEvent event) {
    final message = event.toJsonString();
    for (final client in _clients.toList()) {
      try {
        client.sink.add(message);
      } catch (_) {
        _clients.remove(client);
      }
    }
  }

  int? get boundPort => _server?.port;
}
