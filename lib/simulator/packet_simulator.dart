import 'dart:math';
import '../models/realtime_packet.dart';

class PacketSimulator {
  final _rng = Random();
  final _postures = const [
    'upright',
    'slouch',
    'lean_left',
    'lean_right',
    'forward_lean'
  ];

  Stream<RealtimePacket> stream({
    Duration interval = const Duration(seconds: 2),
  }) async* {
    bool occupied = true;

    while (true) {
      if (_rng.nextDouble() < 0.08) occupied = !occupied;

      final posture = _postures[_rng.nextInt(_postures.length)];
      final conf = 0.6 + _rng.nextDouble() * 0.4;

      final seat = occupied ? 40 + _rng.nextDouble() * 40 : 0.0;
      final lumbar = occupied ? 20 + _rng.nextDouble() * 40 : 0.0;
      final upper = occupied ? 15 + _rng.nextDouble() * 45 : 0.0;

      yield RealtimePacket(
        timestamp: DateTime.now(),
        occupied: occupied,
        posture: posture,
        confidence: conf,
        seatAvg: seat.toDouble(),
        lumbarAvg: lumbar.toDouble(),
        upperBackAvg: upper.toDouble(),
      );

      await Future.delayed(interval);
    }
  }
}
