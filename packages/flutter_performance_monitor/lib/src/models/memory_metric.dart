class MemoryMetric {
  const MemoryMetric({required this.memoryMb});

  final double memoryMb;

  Map<String, dynamic> toJson() => {
        'memory_mb': memoryMb,
      };
}
