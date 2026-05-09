// Fungsi: Dialog ketika badge baru terbuka.
// Koneksi: PracticeScreen, BadgeService.

import 'package:flutter/material.dart';
import '../models/achievement_badge.dart';

class BadgeUnlockDialog extends StatelessWidget {
  final AchievementBadge badge;

  const BadgeUnlockDialog({super.key, required this.badge});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('🎉 Badge Unlocked!'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(badge.icon, style: const TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(badge.title,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(badge.description, textAlign: TextAlign.center),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Continue'),
        )
      ],
    );
  }
}
