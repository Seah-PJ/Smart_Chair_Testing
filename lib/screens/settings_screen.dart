import 'package:flutter/material.dart';
import '../widgets/app_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // --- Device / connection (Phase 2 UI only) ---
  bool autoReconnect = true;
  String deviceName = 'SmartChair-Prototype';
  bool connected = false;

  // --- Goals ---
  double dailyGoalHours = 8;

  // --- Reminders ---
  bool microBreakEnabled = true;
  int microBreakMinutes = 45;

  bool postureAlertEnabled = true;
  int postureAlertSeconds = 20;

  bool quietHoursEnabled = true;
  TimeOfDay quietStart = const TimeOfDay(hour: 23, minute: 0);
  TimeOfDay quietEnd = const TimeOfDay(hour: 7, minute: 0);

  // --- Display ---
  bool use24Hour = true;
  bool showAdvanced = false;

  // --- Data ---
  bool saveHistory = true;

  Future<void> _pickTime({required bool isStart}) async {
    final initial = isStart ? quietStart : quietEnd;
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;
    setState(() {
      if (isStart) {
        quietStart = picked;
      } else {
        quietEnd = picked;
      }
    });
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _confirmClearData() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Clear saved data?'),
        content: const Text('This will remove posture logs and session history stored on this device.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Clear')),
        ],
      ),
    );

    if (ok == true) {
      // Phase 2: UI-only (later connect to DB clear)
      _showSnack('Cleared (demo). Connect this to DB later.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // =========================
          // Device & Connection
          // =========================
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionTitle('Device & Connection'),
                const SizedBox(height: 10),

                LabelValue(label: 'Chair', value: deviceName),
                const SizedBox(height: 10),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Connection status'),
                    SoftPill(text: connected ? 'Connected' : 'Disconnected'),
                  ],
                ),
                const SizedBox(height: 12),

                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Auto reconnect'),
                  subtitle: const Text('Reconnect automatically when chair is nearby'),
                  value: autoReconnect,
                  onChanged: (v) => setState(() => autoReconnect = v),
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          // Phase 2: UI-only (later real BLE scan/pair)
                          setState(() => connected = !connected);
                          _showSnack(connected ? 'Demo: Connected' : 'Demo: Disconnected');
                        },
                        icon: const Icon(Icons.bluetooth),
                        label: Text(connected ? 'Disconnect' : 'Pair / Connect'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // =========================
          // Goals
          // =========================
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionTitle('Goals'),
                const SizedBox(height: 10),

                LabelValue(
                  label: 'Daily sitting goal',
                  value: '${dailyGoalHours.toStringAsFixed(0)} hours',
                ),
                Slider(
                  value: dailyGoalHours,
                  min: 1,
                  max: 12,
                  divisions: 11,
                  label: '${dailyGoalHours.toStringAsFixed(0)}h',
                  onChanged: (v) => setState(() => dailyGoalHours = v),
                ),

                const SizedBox(height: 8),
                const Text(
                  'Tip: This goal is used to calculate your daily progress ring on Dashboard.',
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // =========================
          // Reminders & Alerts
          // =========================
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionTitle('Reminders & Alerts'),
                const SizedBox(height: 10),

                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Micro-break reminders'),
                  subtitle: const Text('Remind you to stand up periodically'),
                  value: microBreakEnabled,
                  onChanged: (v) => setState(() => microBreakEnabled = v),
                ),

                if (microBreakEnabled) ...[
                  const SizedBox(height: 6),
                  _StepperTile(
                    title: 'Reminder interval',
                    valueText: '$microBreakMinutes min',
                    onMinus: microBreakMinutes > 15
                        ? () => setState(() => microBreakMinutes -= 5)
                        : null,
                    onPlus: microBreakMinutes < 120
                        ? () => setState(() => microBreakMinutes += 5)
                        : null,
                  ),
                ],

                const Divider(height: 24),

                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Bad posture alert'),
                  subtitle: const Text('Alert when posture is poor for too long'),
                  value: postureAlertEnabled,
                  onChanged: (v) => setState(() => postureAlertEnabled = v),
                ),

                if (postureAlertEnabled) ...[
                  const SizedBox(height: 6),
                  _StepperTile(
                    title: 'Trigger after',
                    valueText: '$postureAlertSeconds sec',
                    onMinus: postureAlertSeconds > 5
                        ? () => setState(() => postureAlertSeconds -= 5)
                        : null,
                    onPlus: postureAlertSeconds < 120
                        ? () => setState(() => postureAlertSeconds += 5)
                        : null,
                  ),
                ],

                const Divider(height: 24),

                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Quiet hours'),
                  subtitle: const Text('Disable reminders during these times'),
                  value: quietHoursEnabled,
                  onChanged: (v) => setState(() => quietHoursEnabled = v),
                ),

                if (quietHoursEnabled) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _pickTime(isStart: true),
                          child: Text('Start: ${quietStart.format(context)}'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _pickTime(isStart: false),
                          child: Text('End: ${quietEnd.format(context)}'),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 12),

          // =========================
          // Display
          // =========================
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionTitle('Display'),
                const SizedBox(height: 10),

                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Use 24-hour time'),
                  subtitle: const Text('Example: 18:30 instead of 6:30 PM'),
                  value: use24Hour,
                  onChanged: (v) => setState(() => use24Hour = v),
                ),

                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Show advanced debug info'),
                  subtitle: const Text('For testing only (packet rate, timestamps, etc.)'),
                  value: showAdvanced,
                  onChanged: (v) => setState(() => showAdvanced = v),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // =========================
          // Data & Privacy
          // =========================
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionTitle('Data & Privacy'),
                const SizedBox(height: 10),

                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Save posture history'),
                  subtitle: const Text('Store logs locally for reports and trends'),
                  value: saveHistory,
                  onChanged: (v) => setState(() => saveHistory = v),
                ),

                const SizedBox(height: 8),

                OutlinedButton.icon(
                  onPressed: _confirmClearData,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Clear saved data'),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Note: In Phase 2, data stays on your device. Cloud sync can be added later.',
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // =========================
          // About
          // =========================
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionTitle('About'),
                const SizedBox(height: 10),
                const LabelValue(label: 'App version', value: '0.2 (prototype)'),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => _showSnack('Add Help/FAQ later.'),
                  icon: const Icon(Icons.help_outline),
                  label: const Text('Help / FAQ'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => _showSnack('Add feedback email/link later.'),
                  icon: const Icon(Icons.feedback_outlined),
                  label: const Text('Send feedback'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _StepperTile extends StatelessWidget {
  final String title;
  final String valueText;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  const _StepperTile({
    required this.title,
    required this.valueText,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title)),
        IconButton(
          onPressed: onMinus,
          icon: const Icon(Icons.remove_circle_outline),
        ),
        Text(valueText, style: const TextStyle(fontWeight: FontWeight.w700)),
        IconButton(
          onPressed: onPlus,
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
  }
}
