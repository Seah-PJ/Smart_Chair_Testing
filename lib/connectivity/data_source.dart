import '../models/realtime_packet.dart';

abstract class DataSource {
  Stream<RealtimePacket> stream();
  Future<void> dispose();
}
