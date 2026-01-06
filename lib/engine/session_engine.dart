import '../models/realtime_packet.dart';

class SessionEngineState {
  final RealtimePacket? latest;
  final Duration sessionElapsed;
  final Duration todaySitting;

  const SessionEngineState({
    required this.latest,
    required this.sessionElapsed,
    required this.todaySitting,
  });

  static const initial = SessionEngineState(
    latest: null,
    sessionElapsed: Duration.zero,
    todaySitting: Duration.zero,
  );
}

class SessionEngine {
  DateTime? _sessionStart;
  DateTime? _lastTick;
  Duration _todaySitting = Duration.zero;

  SessionEngineState onPacket(SessionEngineState prev, RealtimePacket pkt) {
    Duration sessionElapsed = prev.sessionElapsed;

    if (pkt.occupied) {
      _sessionStart ??= pkt.timestamp;
      sessionElapsed = pkt.timestamp.difference(_sessionStart!);

      if (_lastTick != null) {
        final delta = pkt.timestamp.difference(_lastTick!);
        // sanity check
        if (delta.inSeconds >= 0 && delta.inSeconds < 10) {
          _todaySitting += delta;
        }
      }
      _lastTick = pkt.timestamp;
    } else {
      _sessionStart = null;
      _lastTick = null;
      sessionElapsed = Duration.zero;
    }

    return SessionEngineState(
      latest: pkt,
      sessionElapsed: sessionElapsed,
      todaySitting: _todaySitting,
    );
  }
}
