// Fungsi: Palet warna dan gradient utama untuk tema.
// Koneksi: VoiceMateApp theme, berbagai layar/widget.

import 'package:flutter/material.dart';

class UIPalette {
  static const Color primary = Color(0xFF3B82F6);
  static const Color accent = Color(0xFF7C3AED);
  static const Color accentSoft = Color(0xFF10B981);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF7FAFD);
  static const Color surfaceDarker = Color(0xFFE3EAF3);
  static const Color surfaceDark = Color(0xFF0F172A);
  static const Color cardDark = Color(0xFF111827);
  static const Color textMain = Color(0xFF0F172A);
  static const Color textMuted = Color(0xFF6B7280);

  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [
      Color(0xFFF7FAFF),
      Color(0xFFE6EEFF),
      Color(0xFFF8F5FF),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient glassGradient = LinearGradient(
    colors: [
      Color(0xFFFFFFFF),
      Color(0xF2FFFFFF),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
