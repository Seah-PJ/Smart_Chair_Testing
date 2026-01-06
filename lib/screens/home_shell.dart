import 'dart:async';
import 'package:flutter/material.dart';

import '../engine/session_engine.dart';
import '../models/realtime_packet.dart';
import '../simulator/packet_simulator.dart';

import '../database/posture_log_dao.dart'; // <-- Phase 2: DB logging
import 'dashboard_screen.dart';
import 'reports_screen.dart';
import 'settings_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;

  // Phase 1 input: simulator (Phase 2B later: BLE source)
  final PacketSimulator _sim = PacketSimulator();

  // App logic
  final SessionEngine _engine = SessionEngine();

  // Phase 2: database logger
  final PostureLogDao _dao = PostureLogDao();

  StreamSubscription<RealtimePacket>? _sub;
  SessionEngineState _state = SessionEngineState.initial;

  // Optional: simple throttle so DB insert doesn't stack if packet rate increases
  DateTime? _lastSavedAt;
  final Duration _saveEvery = const Duration(seconds: 2);

  @override
  void initState() {
    super.initState();

    _sub = _sim.stream().listen(
          (pkt) {
        // 1) Update UI state (fast)
        setState(() {
          _state = _engine.onPacket(_state, pkt);
        });

        // 2) Save to DB (async, does not block UI)
        _savePacket(pkt);
      },
      onError: (e, st) {
        debugPrint('Stream error: $e');
      },
    );
  }

  Future<void> _savePacket(RealtimePacket pkt) async {
    final now = DateTime.now();

    // Throttle inserts if needed (keep DB light)
    if (_lastSavedAt != null && now.difference(_lastSavedAt!) < _saveEvery) return;
    _lastSavedAt = now;

    try {
      await _dao.insertPacket(pkt);
    } catch (e) {
      debugPrint('DB insert failed: $e');
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(state: _state),
      ReportsScreen(state: _state), // if your ReportsScreen doesn’t take state, tell me
      const SettingsScreen(),
    ];

    return Scaffold(
      body: screens[index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (v) => setState(() => index = v),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            label: 'Reports',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
