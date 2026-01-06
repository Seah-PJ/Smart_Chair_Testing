import 'package:flutter/material.dart';
import '../engine/session_engine.dart';
import '../widgets/app_card.dart';
import '../widgets/simple_weekly_bars.dart';

class ReportsScreen extends StatelessWidget {
  final SessionEngineState state;
  const ReportsScreen({super.key, required this.state});

  String _fmtHM(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    return '${h}h ${m.toString().padLeft(2, '0')}m';
  }

  @override
  Widget build(BuildContext context) {
    // Placeholder weekly values (Phase 2: replace with DB query)
    final weekly = <double>[0.25, 0.35, 0.30, 0.28, 0.45, 0.55, 0.80];

    // Placeholder insights (Phase 2: compute from DB)
    const postureScore = 85;
    const deltaScore = 5;
    const deltaHours = -1;

    return Scaffold(
      appBar: AppBar(
        title: const Text('WEEKLY REPORT'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Export',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Demo: Export feature (Phase 3)')),
              );
            },
            icon: const Icon(Icons.ios_share_outlined),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TOTAL SITTING DURATION',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SimpleWeeklyBars(values: weekly),
                  const SizedBox(height: 10),
                  Text(
                    "Today's sitting (live): ${_fmtHM(state.todaySitting)}",
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'POSTURE SCORE',
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '$postureScore / 100',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text('Good overall posture this week.'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'VS LAST WEEK',
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '+$deltaScore points score',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${deltaHours < 0 ? '' : '+'}$deltaHours hour duration',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Aim to keep breaks consistent.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'HIGHLIGHTS',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: const [
                      Icon(Icons.warning_amber_rounded),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Most common issue: Slouching during long sessions.',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text('Action: add a micro-break reminder every 45 minutes.'),
                ],
              ),
            ),

            const SizedBox(height: 12),

            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'EDUCATIONAL INSIGHTS',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const _Bullet(text: 'Micro-breaks reduce muscle fatigue and stiffness.'),
                  const _Bullet(text: 'Keep lumbar supported to reduce lower-back load.'),
                  const _Bullet(text: 'Screen height at eye level helps prevent forward head posture.'),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Demo: Save report feature (Phase 3)')),
                      );
                    },
                    icon: const Icon(Icons.download_outlined),
                    label: const Text('Export report'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  final String text;
  const _Bullet({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('•  ', style: TextStyle(fontWeight: FontWeight.w800)),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
