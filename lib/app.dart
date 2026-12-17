import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'theme/liquid_theme.dart';

class LiquidCodeApp extends StatelessWidget {
  const LiquidCodeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LiquidCode',
      debugShowCheckedModeBanner: false,
      theme: LiquidTheme.dark(),
      home: const HomeScreen(),
    );
  }
}
