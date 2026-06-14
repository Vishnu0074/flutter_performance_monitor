class FrameMetric {
  const FrameMetric({
    required this.fps,
    required this.frameTimeMs,
    required this.droppedFrames,
  });

  final double fps;
  final double frameTimeMs;
  final int droppedFrames;

  Map<String, dynamic> toJson() => {
        'fps': fps,
        'frame_time': frameTimeMs,
        'dropped_frames': droppedFrames,
      };
}
