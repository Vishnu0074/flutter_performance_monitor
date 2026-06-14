class RebuildMetric {
  const RebuildMetric({
    required this.widget,
    required this.rebuilds,
  });

  final String widget;
  final int rebuilds;

  Map<String, dynamic> toJson() => {
        'widget': widget,
        'rebuilds': rebuilds,
      };
}
