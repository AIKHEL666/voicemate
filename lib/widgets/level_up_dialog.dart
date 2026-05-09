// Fungsi: Dialog saat level naik.
// Koneksi: PracticeScreen.

import 'package:flutter/material.dart';

import '../utils/ui_palette.dart';

class LevelUpDialog extends StatelessWidget {
  final int level;
  final String levelName;

  const LevelUpDialog({
    Key? key,
    required this.level,
    required this.levelName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [UIPalette.surface, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: UIPalette.primary.withValues(alpha: 0.18),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: UIPalette.primary.withValues(alpha: 0.12),
                ),
                child: const Icon(
                  Icons.emoji_events,
                  color: UIPalette.primary,
                  size: 32,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "Level naik!",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "Kamu mencapai level $level",
                style: const TextStyle(
                  fontSize: 16,
                  color: UIPalette.textMuted,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: UIPalette.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  levelName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: UIPalette.primary,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Lanjutkan"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
