// Fungsi: Header sapaan pengguna + ringkas progres level.
// Koneksi: PracticeScreen, TrainingPathScreen, ListeningGameScreen.

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../utils/ui_palette.dart';

class WelcomeHeader extends StatelessWidget {
  final String? overrideName;

  const WelcomeHeader({super.key, this.overrideName});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final name = overrideName ??
        user?.displayName?.trim() ??
        (user?.email != null
            ? user!.email!.split('@').first
            : 'teman');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: UIPalette.primary.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Selamat datang,",
            style: TextStyle(
              color: UIPalette.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            name,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: UIPalette.textMain,
            ),
          ),
        ],
      ),
    );
  }
}
