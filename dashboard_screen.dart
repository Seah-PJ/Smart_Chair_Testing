import 'package:flutter/material.dart';

import '../models/realtime_packet.dart';

class DashboardScreen extends StatefulWidget {
  /// Accept whatever app state you pass from HomeShell
  /// (so DashboardScreen(state: _state) compiles)
  final dynamic state;

  const DashboardScreen({
    super.key,
    required this.state,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // Default daily sitting limit/goal shown in UI (can be persisted later)
  double _goalHours = 6.0;

  @override
  Widget build(BuildContext context) {
    final pkt = _tryGetPacket(widget.state);
    final todaySitting = _tryGetTodaySitting(widget.state) ?? Duration.zero;

    final occupied = pkt?.occupied ?? false;
    final posture = pkt?.posture ?? '—';
    final conf = pkt?.confidence ?? 0.0;

    final seatAvg = pkt?.seatAvg ?? 0.0;
    final lumbarAvg = pkt?.lumbarAvg ?? 0.0;
    final upperBackAvg = pkt?.upperBackAvg ?? 0.0;

    final recTitle = occupied ? 'RECOMMENDED' : 'RECOMMENDED';
    final recText = _recommendationText(
      occupied: occupied,
      posture: posture,
      confidence: conf,
    );

    final progress = _calcProgress(todaySitting, _goalHours);

    return Scaffold(
      backgroundColor: const Color(0xFFEFF7F7),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ---------- Header ----------
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'AI POSTURE COACH',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => _showInfo(context),
                    icon: const Icon(Icons.info_outline),
                    tooltip: 'Info',
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // ---------- Status chips (Wrap avoids overflow) ----------
              Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _StatusChip(
                    label: occupied ? 'Occupied' : 'Not occupied',
                    icon: occupied ? Icons.event_seat : Icons.chair_outlined,
                  ),
                  _StatusChip(
                    label: occupied ? 'Adjust posture' : 'Waiting',
                    icon: occupied ? Icons.accessibility_new : Icons.hourglass_top,
                  ),
                  _LiveDot(isLive: occupied),
                ],
              ),

              const SizedBox(height: 14),

              // ---------- Two main cards (responsive) ----------
              LayoutBuilder(
                builder: (context, c) {
                  final narrow = c.maxWidth < 430;

                  final left = _TodaySittingCard(
                    todaySitting: todaySitting,
                    goalHours: _goalHours,
                    progress: progress,
                  );

                  final right = _RecommendationCard(
                    title: recTitle,
                    message: recText,
                    onRemindBreak: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Break reminder set (demo).')),
                      );
                    },
                    onLearnMore: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Learn more (demo).')),
                      );
                    },
                  );

                  if (narrow) {
                    return Column(
                      children: [
                        left,
                        const SizedBox(height: 12),
                        right,
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: left),
                      const SizedBox(width: 12),
                      Expanded(child: right),
                    ],
                  );
                },
              ),

              const SizedBox(height: 14),

              // ---------- Custom goal ----------
              _GoalCard(
                goalHours: _goalHours,
                onChanged: (v) => setState(() => _goalHours = v),
              ),

              const SizedBox(height: 14),

              // ---------- Metrics ----------
              LayoutBuilder(
                builder: (context, c) {
                  final narrow = c.maxWidth < 380;

                  final m1 = _MetricPill(
                    icon: Icons.warning_amber_rounded,
                    title: 'Posture',
                    value: _prettyPosture(posture),
                  );

                  final m2 = _MetricPill(
                    icon: Icons.auto_graph_rounded,
                    title: 'Confidence',
                    value: conf.toStringAsFixed(2),
                  );

                  if (narrow) {
                    return Column(
                      children: [
                        Row(children: [Expanded(child: m1), const SizedBox(width: 12), Expanded(child: m2)]),
                      ],
                    );
                  }

                  return Row(
                    children: [
                      Expanded(child: m1),
                      const SizedBox(width: 12),
                      Expanded(child: m2),
                    ],
                  );
                },
              ),

              const SizedBox(height: 12),

              LayoutBuilder(
                builder: (context, c) {
                  final narrow = c.maxWidth < 500;

                  final a = _MetricTile(
                    icon: Icons.grid_view_rounded,
                    title: 'Seat avg',
                    value: seatAvg.toStringAsFixed(1),
                  );
                  final b = _MetricTile(
                    icon: Icons.back_hand_rounded,
                    title: 'Lumbar avg',
                    value: lumbarAvg.toStringAsFixed(1),
                  );
                  final d = _MetricTile(
                    icon: Icons.airline_seat_recline_normal_rounded,
                    title: 'Upper-back avg',
                    value: upperBackAvg.toStringAsFixed(1),
                  );

                  if (narrow) {
                    return Column(
                      children: [
                        Row(children: [Expanded(child: a), const SizedBox(width: 12), Expanded(child: b)]),
                        const SizedBox(height: 12),
                        Row(children: [Expanded(child: d)]),
                      ],
                    );
                  }

                  return Row(
                    children: [
                      Expanded(child: a),
                      const SizedBox(width: 12),
                      Expanded(child: b),
                      const SizedBox(width: 12),
                      Expanded(child: d),
                    ],
                  );
                },
              ),

              const SizedBox(height: 10),

              // ---------- Timestamp ----------
              Text(
                pkt == null
                    ? 'Last update: —'
                    : 'Last update: ${pkt.timestamp.toLocal()}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- Helpers (safe getters) ----------------

  RealtimePacket? _tryGetPacket(dynamic state) {
    // Common field names people use
    try {
      final v = state.latest;
      if (v is RealtimePacket?) return v;
    } catch (_) {}
    try {
      final v = state.latestPacket;
      if (v is RealtimePacket?) return v;
    } catch (_) {}
    try {
      final v = state.packet;
      if (v is RealtimePacket?) return v;
    } catch (_) {}
    return null;
  }

  Duration? _tryGetTodaySitting(dynamic state) {
    // Try to support both "todaySitting" and "sessionElapsed"
    try {
      final v = state.todaySitting;
      if (v is Duration) return v;
    } catch (_) {}
    try {
      final v = state.sessionElapsed;
      if (v is Duration) return v;
    } catch (_) {}
    try {
      final v = state.elapsed;
      if (v is Duration) return v;
    } catch (_) {}
    return null;
  }

  double _calcProgress(Duration today, double goalHours) {
    final goalMinutes = (goalHours * 60.0).clamp(1.0, 24.0 * 60.0);
    final p = today.inMinutes / goalMinutes;
    if (p.isNaN || p.isInfinite) return 0;
    return p.clamp(0.0, 1.0);
  }

  String _prettyPosture(String p) {
    switch (p) {
      case 'lean_left':
        return 'Lean left';
      case 'lean_right':
        return 'Lean right';
      case 'forward_lean':
        return 'Forward lean';
      default:
        if (p.isEmpty || p == '—') return '—';
        return p[0].toUpperCase() + p.substring(1);
    }
  }

  String _recommendationText({
    required bool occupied,
    required String posture,
    required double confidence,
  }) {
    if (!occupied) {
      return 'No user detected.\nSit down to start tracking.';
    }

    // If confidence is low, be careful with advice
    if (confidence < 0.65) {
      return 'Reading is uncertain.\nTry to sit still for a moment.';
    }

    switch (posture) {
      case 'slouch':
        return 'Try pulling your shoulders back and engaging your core gently.';
      case 'forward_lean':
        return 'Bring your head back over your shoulders and relax your neck.';
      case 'lean_left':
        return 'Shift weight to center—keep hips even and shoulders level.';
      case 'lean_right':
        return 'Shift weight to center—keep hips even and shoulders level.';
      case 'upright':
      default:
        return 'Good posture detected.\nMaintain neutral spine and breathe steadily.';
    }
  }

  void _showInfo(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('About goals'),
        content: const Text(
          'The sitting goal acts like a daily limit and helps the app show progress.\n'
              'You can also add break reminders later (e.g., every 45 minutes).',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
        ],
      ),
    );
  }
}

// ---------------- UI Widgets ----------------

class _StatusChip extends StatelessWidget {
  final String label;
  final IconData icon;

  const _StatusChip({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(label, overflow: TextOverflow.ellipsis),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      backgroundColor: Colors.white.withOpacity(0.92),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    );
  }
}

class _LiveDot extends StatelessWidget {
  final bool isLive;

  const _LiveDot({required this.isLive});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 8, color: isLive ? Colors.green : Colors.grey),
        const SizedBox(width: 6),
        Text(
          isLive ? 'Live' : 'Idle',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _TodaySittingCard extends StatelessWidget {
  final Duration todaySitting;
  final double goalHours;
  final double progress;

  const _TodaySittingCard({
    required this.todaySitting,
    required this.goalHours,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final h = todaySitting.inHours;
    final m = todaySitting.inMinutes.remainder(60);

    return _SoftCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "TODAY'S SITTING",
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),
            Center(
              child: SizedBox(
                width: 160,
                height: 160,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 10,
                      backgroundColor: const Color(0xFFE2EEEE),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${h.toString().padLeft(2, '0')} HOURS',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${m.toString().padLeft(2, '0')} MINUTES',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Text('Goal', style: TextStyle(fontWeight: FontWeight.w700)),
                const Spacer(),
                Text(
                  '${goalHours.toStringAsFixed(0)} hours/day',
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback onRemindBreak;
  final VoidCallback onLearnMore;

  const _RecommendationCard({
    required this.title,
    required this.message,
    required this.onRemindBreak,
    required this.onLearnMore,
  });

  @override
  Widget build(BuildContext context) {
    return _SoftCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFDDF3F1),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
              ),
            ),
            const SizedBox(height: 10),
            Text(message, style: const TextStyle(height: 1.25, fontWeight: FontWeight.w600)),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onRemindBreak,
                icon: const Icon(Icons.timer_outlined),
                label: const Text('Remind break'),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onLearnMore,
                icon: const Icon(Icons.school_outlined),
                label: const Text('Learn more'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final double goalHours;
  final ValueChanged<double> onChanged;

  const _GoalCard({
    required this.goalHours,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return _SoftCard(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('CUSTOM GOAL', style: TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            Text(
              'Daily: ${goalHours.toStringAsFixed(0)} hours',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Slider(
              value: goalHours,
              min: 1,
              max: 12,
              divisions: 11,
              label: '${goalHours.toStringAsFixed(0)}h',
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricPill extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _MetricPill({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return _SoftCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFFDDF3F1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w900)),
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _MetricTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return _SoftCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFFDDF3F1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w900)),
          ],
        ),
      ),
    );
  }
}

class _SoftCard extends StatelessWidget {
  final Widget child;
  const _SoftCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white.withOpacity(0.92),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: child,
    );
  }
}
