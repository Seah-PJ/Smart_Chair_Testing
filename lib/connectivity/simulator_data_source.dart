import '../models/realtime_packet.dart';
import '../simulator/packet_simulator.dart';
import 'data_source.dart';

class SimulatorDataSource implements DataSource {
  final PacketSimulator _sim = PacketSimulator();

  @override
  Stream<RealtimePacket> stream() => _sim.stream();

  @override
  Future<void> dispose() async {}
}
