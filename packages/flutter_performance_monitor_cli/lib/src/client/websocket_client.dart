import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../session/session_store.dart';

/// Connects to the Flutter app's WebSocket server and ingests events.
class WebSocketClient {
  WebSocketClient({
    required this.host,
    required this.port,
    required this.store,
  });

  final String host;
  final int port;
  final SessionStore store;

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;

  Future<void> connect({int maxRetries = 30, Duration retryDelay = const Duration(seconds: 1)}) async {
    for (var attempt = 0; attempt < maxRetries; attempt++) {
      try {
        _channel = WebSocketChannel.connect(Uri.parse('ws://$host:$port'));
        _subscription = _channel!.stream.listen(
          (message) {
            final decoded = jsonDecode(message as String) as Map<String, dynamic>;
            store.ingest(decoded);
          },
          onError: (_) {},
          onDone: () {},
        );
        return;
      } catch (_) {
        await Future<void>.delayed(retryDelay);
      }
    }
    throw StateError('Failed to connect to ws://$host:$port after $maxRetries attempts');
  }

  Future<void> disconnect() async {
    await _subscription?.cancel();
    await _channel?.sink.close();
    _subscription = null;
    _channel = null;
  }
}
