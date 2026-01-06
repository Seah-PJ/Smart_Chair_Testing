import 'package:flutter/material.dart';
import '../engine/session_engine.dart';
import '../widgets/app_card.dart';
import '../widgets/progress_ring.dart';

class DashboardScreen extends StatefulWidget {
  final SessionEngineState state;
  const DashboardScreen({super.key, required this.state});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  double goalHours = 8; // custom goal (Phase 2: store in settings later)

  String _fmtHM(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    return '${h}h ${m.toString().padLeft(2, '0')}m';
  }

  String _fmtRing(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    return '$h HOURS\n$m MINUTES';
  }

  double _progress(Duration sitting) {
    final goal = Duration(minutes: (goalHours * 60).round());
    if (goal.inSeconds <= 0) return 0;
    return (sitting.inSeconds / goal.inSeconds).clamp(0, 1);
  }

  String _postureDisplay(String p) {
    switch (p) {
      case 'upright':
        return 'Upright';
      case 'slouch':
        return 'Slouch';
      case 'lean_left':
        return 'Lean Left';
      case 'lean_right':
        return 'Lean Right';
      case 'forward_lean':
        return 'Forward Lean';
      default:
        return p;
    }
  }

  IconData _postureIcon(String p) {
    switch (p) {
      case 'upright':
        return Icons.check_circle_outline;
      case 'slouch':
        return Icons.warning_amber_rounded;
      case 'lean_left':
      case 'lean_right':
        return Icons.swap_horiz;
      case 'forward_lean':
        return Icons.south;
      default:
        return Icons.accessibility_new;
    }
  }

  String _coachTip(String posture, bool occupied) {
    if (!occupied) return 'No user detected. Sit down to start tracking.';
    if (posture == 'upright') return 'Great! Keep your shoulders relaxed and screen at eye level.';
    if (posture == 'slouch') return 'Try pulling your shoulders back and engage your core gently.';
    if (posture == 'lean_left') return 'Shift your weight to center. Keep hips evenly supported.';
    if (posture == 'lean_right') return 'Shift your weight to center. Keep hips evenly supported.';
    if (posture == 'forward_lean') return 'Bring your back closer to the backrest. Adjust screen distance.';
    return 'Maintain a neutral spine and use lumbar support.';
  }

  String _actionChip(String posture, bool occupied) {
    if (!occupied) return 'Waiting';
    if (posture == 'upright') return 'Good posture';
    return 'Adjust posture';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pkt = widget.state.latest;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI POSTURE COACH'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Info',
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Dashboard'),
                  content: const Text(
                    'This screen shows real-time posture, today sitting duration, and pressure summaries. '
                        'In Phase 2B, simulator will be replaced by BLE packets from your chair.',
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
                  ],
                ),
              );
            },
            icon: const Icon(Icons.info_outline),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: pkt == null
            ? AppCard(
          child: Row(
            children: const [
              CircularProgressIndicator(),
              SizedBox(width: 12),
              Expanded(child: Text('Waiting for data...')),
            ],
          ),
        )
            : ListView(
          children: [
            // ---- Header: status chips ----
            Row(
              children: [
                SoftPill(text: pkt.occupied ? 'Occupied' : 'Not occupied'),
                const SizedBox(width: 8),
                SoftPill(text: _actionChip(pkt.posture, pkt.occupied)),
                const Spacer(),
                Icon(Icons.circle, size: 10, color: pkt.occupied ? cs.primary : cs.outline),
                const SizedBox(width: 6),
                Text(
                  pkt.occupied ? 'Live' : 'Idle',
                  style: Theme.of(context).textTheme.bodySmall,
                )
              ],
            ),

            const SizedBox(height: 12),

            // ---- Top row: Today ring + action ----
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 6,
                  child: AppCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("TODAY'S SITTING",
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            )),
                        const SizedBox(height: 12),
                        Center(
                          child: ProgressRing(
                            progress: _progress(widget.state.todaySitting),
                            centerText: _fmtRing(widget.state.todaySitting),
                            size: 170,
                          ),
                        ),
                        const SizedBox(height: 12),
                        LabelValue(label: 'Goal', value: '${goalHours.toStringAsFixed(0)} hours/day'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 5,
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: const [
                            SoftPill(text: 'RECOMMENDED'),
                            SizedBox(width: 8),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _coachTip(pkt.posture, pkt.occupied),
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Demo: Break reminder sent')),
                                  );
                                },
                                icon: const Icon(Icons.timer_outlined),
                                label: const Text('Remind break'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text('Posture tips'),
                                content: const Text(
                                  'In later phases, this can become a “Coach” screen with more tips, '
                                      'education for MSD reduction, and goals.',
                                ),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
                                ],
                              ),
                            );
                          },
                          icon: const Icon(Icons.school_outlined),
                          label: const Text('Learn more'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ---- Custom goal slider (spacious) ----
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('CUSTOM GOAL',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      )),
                  const SizedBox(height: 8),
                  Text('Daily: ${goalHours.toStringAsFixed(0)} hours',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      )),
                  const SizedBox(height: 6),
                  Slider(
                    value: goalHours,
                    min: 1,
                    max: 12,
                    divisions: 11,
                    label: '${goalHours.toStringAsFixed(0)}h',
                    onChanged: (v) => setState(() => goalHours = v),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ---- Grid metrics ----
            Row(
              children: [
                Expanded(
                  child: _MiniMetricCard(
                    icon: _postureIcon(pkt.posture),
                    title: 'Posture',
                    value: _postureDisplay(pkt.posture),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MiniMetricCard(
                    icon: Icons.verified_outlined,
                    title: 'Confidence',
                    value: pkt.confidence.toStringAsFixed(2),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _MiniMetricCard(
                    icon: Icons.event_seat_outlined,
                    title: 'Seat avg',
                    value: pkt.seatAvg.toStringAsFixed(1),
                    subtitle: '0–100',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MiniMetricCard(
                    icon: Icons.back_hand_outlined,
                    title: 'Lumbar avg',
                    value: pkt.lumbarAvg.toStringAsFixed(1),
                    subtitle: '0–100',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ---- Pressure + Session ----
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('DETAILS',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      )),
                  const SizedBox(height: 10),
                  LabelValue(label: 'Session timer', value: _fmtHM(widget.state.sessionElapsed)),
                  const SizedBox(height: 8),
                  LabelValue(label: 'Upper-back avg', value: pkt.upperBackAvg.toStringAsFixed(1)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.update, size: 16, color: cs.outline),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Last update: ${pkt.timestamp.toLocal()}',
                          style: Theme.of(context).textTheme.bodySmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),

            const SizedBox(height: 18),
          ],
        ),
      ),
    );
  }
}

class _MiniMetricCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String? subtitle;

  const _MiniMetricCard({
    required this.icon,
    required this.title,
    required this.value,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: cs.primary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: cs.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 4),
                Text(value,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    )),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
                ]
              ],
            ),
          ),
        ],
      ),
    );
  }
}
