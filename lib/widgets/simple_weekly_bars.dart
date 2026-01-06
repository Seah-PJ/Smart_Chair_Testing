import 'package:flutter/material.dart';

class SimpleWeeklyBars extends StatelessWidget {
  /// 7 values for Sun..Sat (0..1)
  final List<double> values;

  const SimpleWeeklyBars({super.key, required this.values})
      : assert(values.length == 7);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    const labels = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];

    return SizedBox(
      height: 150,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(7, (i) {
          final v = values[i].clamp(0, 1);
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        height: 120.0 * v,
                        decoration: BoxDecoration(
                          color: cs.primary.withOpacity(0.55),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(labels[i], style: Theme.of(context).textTheme.labelSmall),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
