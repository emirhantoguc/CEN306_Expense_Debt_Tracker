import 'package:flutter/material.dart';

import '../controllers/settings_controller.dart';
import '../core/theme/app_theme.dart';
import '../ui/pages/app_shell_page.dart';

class TrackerApp extends StatelessWidget {
  const TrackerApp({super.key, required this.settingsController});

  final SettingsController settingsController;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: settingsController,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Expense & Debt Tracker',
          themeMode: settingsController.themeMode,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          home: const AppShellPage(),
        );
      },
    );
  }
}
