import 'package:flutter_performance_manager_cli/src/report/recommendation_engine.dart';
import 'package:flutter_performance_manager_cli/src/session/session_store.dart';
import 'package:test/test.dart';

void main() {
  group('SessionStore', () {
    test('ingests frame events', () {
      final store = SessionStore();
      store.ingest({
        'type': 'frame',
        'ts': 1,
        'data': {'fps': 59, 'dropped_frames': 3},
      });

      expect(store.fps, 59);
      expect(store.droppedFrames, 3);
    });

    test('tracks top rebuilds', () {
      final store = SessionStore();
      store.ingest({
        'type': 'rebuild',
        'ts': 1,
        'data': {'widget': 'StudentCard', 'rebuilds': 412},
      });
      store.ingest({
        'type': 'rebuild',
        'ts': 2,
        'data': {'widget': 'ProfileCard', 'rebuilds': 220},
      });

      expect(store.topRebuilds.first.key, 'StudentCard');
      expect(store.topRebuilds.first.value, 412);
    });
  });

  group('RecommendationEngine', () {
    test('suggests fixes for high rebuild counts', () {
      final store = SessionStore();
      store.rebuildCounts['StudentCard'] = 2300;

      final engine = RecommendationEngine();
      final recs = engine.analyze(store);

      expect(recs, isNotEmpty);
      expect(recs.first.title, 'StudentCard');
      expect(recs.first.suggestions, contains('Add const constructor'));
    });

    test('suggests fixes for slow APIs', () {
      final store = SessionStore();
      store.networkDurations['/students'] = [1200, 1800, 1500];

      final engine = RecommendationEngine();
      final recs = engine.analyze(store);

      expect(recs.any((r) => r.title == '/students'), isTrue);
    });
  });
}
