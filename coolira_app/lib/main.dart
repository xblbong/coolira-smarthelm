import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'features/dashboard/presentation/dashboard_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: CooliraApp(),
    ),
  );
}

class CooliraApp extends StatelessWidget {
  const CooliraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Coolira',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const DashboardScreen(),
    );
  }
}
