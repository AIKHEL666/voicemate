// Fungsi: Widget progress bar level ke tingkat berikutnya.
// Koneksi: ProgressScreen.

import 'package:flutter/material.dart';

import '../utils/ui_palette.dart';

class LevelProgressBar extends StatelessWidget {
  final double progress; // 0.0 - 1.0

  const LevelProgressBar({
    Key? key,
    required this.progress,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final double safeProgress = progress.clamp(0.0, 1.0).toDouble();

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: safeProgress),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) {
          return Stack(
            children: [
              Container(
                height: 14,
                color: UIPalette.surfaceDarker,
              ),
              FractionallySizedBox(
                widthFactor: value,
                child: Container(
                  height: 14,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [UIPalette.primary, UIPalette.accent],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
