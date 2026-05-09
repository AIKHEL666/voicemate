// Fungsi: Tombol AppBar untuk siklus tema terang/gelap/sistem.
// Koneksi: themeController, berbagai AppBar di layar.

import 'package:flutter/material.dart';

import '../utils/theme_controller.dart';

class ThemeToggleAction extends StatelessWidget {
  const ThemeToggleAction({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: themeController,
      builder: (_, __) {
        final isDark = themeController.isDark;
        IconData icon;
        String tooltip;
        switch (themeController.themeMode) {
          case ThemeMode.light:
            icon = Icons.nightlight_round;
            tooltip = 'Mode gelap';
            break;
          case ThemeMode.dark:
            icon = Icons.sunny;
            tooltip = 'Ikuti sistem';
            break;
          case ThemeMode.system:
            icon = Icons.settings_brightness_rounded;
            tooltip = 'Mode terang';
            break;
        }
        return IconButton(
          onPressed: () => themeController.toggleMode(),
          icon: Icon(icon),
          tooltip: tooltip,
          color: isDark ? Colors.white : Theme.of(context).colorScheme.primary,
        );
      },
    );
  }
}
