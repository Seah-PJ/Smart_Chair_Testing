import '../models/realtime_packet.dart';
import 'app_db.dart';

class PostureLogDao {
  Future<void> insertPacket(RealtimePacket pkt) async {
    final db = await AppDb.instance;
    await db.insert('posture_log', {
      'timestamp_ms': pkt.timestamp.millisecondsSinceEpoch,
      'occupied': pkt.occupied ? 1 : 0,
      'posture': pkt.posture,
      'confidence': pkt.confidence,
      'seat_avg': pkt.seatAvg,
      'lumbar_avg': pkt.lumbarAvg,
      'upper_back_avg': pkt.upperBackAvg,
    });
  }

  Future<int> countTodayPackets() async {
    final db = await AppDb.instance;
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final startMs = start.millisecondsSinceEpoch;

    final result = await db.rawQuery(
      'SELECT COUNT(*) as c FROM posture_log WHERE timestamp_ms >= ?',
      [startMs],
    );
    return (result.first['c'] as int?) ?? 0;
  }

  Future<Map<String, int>> postureBreakdownToday() async {
    final db = await AppDb.instance;
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day).millisecondsSinceEpoch;

    final rows = await db.rawQuery('''
      SELECT posture, COUNT(*) as c
      FROM posture_log
      WHERE timestamp_ms >= ?
      GROUP BY posture
    ''', [start]);

    final map = <String, int>{};
    for (final r in rows) {
      map[r['posture'] as String] = (r['c'] as int?) ?? 0;
    }
    return map;
  }
}
