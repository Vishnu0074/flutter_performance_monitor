import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/event_callback.dart';
import '../models/performance_event.dart';
import '../models/screen_metric.dart';

/// Tracks navigation events and time spent on each screen.
class PerformanceNavigatorObserver extends NavigatorObserver {
  PerformanceNavigatorObserver({required this.onEvent});

  final PerformanceEventCallback onEvent;

  String? _currentScreen;
  DateTime? _screenEnteredAt;

  void _emitScreen(String screen) {
    if (_currentScreen != null && _screenEnteredAt != null) {
      final seconds =
          DateTime.now().difference(_screenEnteredAt!).inSeconds;
      onEvent(
        PerformanceEvent(
          type: EventTypes.navigation,
          ts: DateTime.now().millisecondsSinceEpoch,
          data: ScreenMetric(
            screen: _currentScreen!,
            timeSpentSeconds: seconds,
          ).toJson(),
        ),
      );
    }

    _currentScreen = screen;
    _screenEnteredAt = DateTime.now();

    onEvent(
      PerformanceEvent(
        type: EventTypes.navigation,
        ts: DateTime.now().millisecondsSinceEpoch,
        data: {'screen': screen, 'event': 'enter'},
      ),
    );
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    final name = _routeName(route);
    if (name != null) _emitScreen(name);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    if (newRoute != null) {
      final name = _routeName(newRoute);
      if (name != null) _emitScreen(name);
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    if (previousRoute != null) {
      final name = _routeName(previousRoute);
      if (name != null) _emitScreen(name);
    }
  }

  String? _routeName(Route<dynamic> route) {
    return route.settings.name ?? route.settings.arguments?.toString();
  }

  String? get currentScreen => _currentScreen;
}
