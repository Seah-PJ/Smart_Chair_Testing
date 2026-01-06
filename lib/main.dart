import 'package:flutter/material.dart';
import 'screens/home_shell.dart';

void main() => runApp(const SmartChairMVP());

class SmartChairMVP extends StatelessWidget {
  const SmartChairMVP({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Chair MVP',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6ECBD0)),
        scaffoldBackgroundColor: const Color(0xFFEAF7F8),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
      ),
      home: const HomeShell(),
    );
  }
}
