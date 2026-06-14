class ScreenMetric {
  const ScreenMetric({
    required this.screen,
    required this.timeSpentSeconds,
  });

  final String screen;
  final int timeSpentSeconds;

  Map<String, dynamic> toJson() => {
        'screen': screen,
        'time_spent': timeSpentSeconds,
      };
}
