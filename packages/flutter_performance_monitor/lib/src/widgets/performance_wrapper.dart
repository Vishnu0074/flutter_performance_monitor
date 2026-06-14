import 'package:flutter/widgets.dart';

import '../collectors/rebuild_collector.dart';

/// Wraps a widget to track rebuild counts by [name].
class TrackRebuild extends StatefulWidget {
  const TrackRebuild({
    super.key,
    required this.name,
    required this.child,
  });

  final String name;
  final Widget child;

  @override
  State<TrackRebuild> createState() => _TrackRebuildState();
}

class _TrackRebuildState extends State<TrackRebuild> {
  @override
  Widget build(BuildContext context) {
    RebuildCollector.instance.record(widget.name);
    return widget.child;
  }
}
