class RealtimePacket {
  final DateTime timestamp;
  final bool occupied;
  final String posture;
  final double confidence;

  final double seatAvg;
  final double lumbarAvg;
  final double upperBackAvg;

  const RealtimePacket({
    required this.timestamp,
    required this.occupied,
    required this.posture,
    required this.confidence,
    required this.seatAvg,
    required this.lumbarAvg,
    required this.upperBackAvg,
  });
}
