import 'package:flutter/material.dart';

class GradientBackground extends StatelessWidget {
  const GradientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? const [Color(0xFF0B1327), Color(0xFF0F1F3F), Color(0xFF09101F)]
              : const [Color(0xFFEFF2FF), Color(0xFFF8FBFF), Color(0xFFF7F8FC)],
        ),
      ),
      child: child,
    );
  }
}
