// Fungsi: Form login/daftar + validasi password + mode tamu; UI kartu kaca; toggle tema.
// Koneksi: FirebaseAuth, UIPalette, ThemeToggleAction.

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/ui_palette.dart';
import '../widgets/theme_toggle.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();

  bool isLogin = true;
  String error = "";
  bool obscurePassword = true;

  Future<void> submit() async {
    if (!isLogin) {
      final password = passwordController.text.trim();
      if (!_isPasswordStrong(password)) {
        setState(() {
          error =
              "Password minimal 8 karakter, mengandung huruf, angka, dan simbol (@, !, #, dll).";
        });
        return;
      }
    }

    try {
      if (isLogin) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );
      } else {
        final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );
        if (nameController.text.trim().isNotEmpty) {
          await cred.user?.updateDisplayName(nameController.text.trim());
          await cred.user?.reload();
        }
      }
    } catch (e) {
      setState(() {
        error = e.toString();
      });
    }
  }

  bool _isPasswordStrong(String password) {
    final hasMinLen = password.length >= 8;
    final hasLetter = RegExp(r'[A-Za-z]').hasMatch(password);
    final hasDigit = RegExp(r'\d').hasMatch(password);
    final hasSymbol = RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-]').hasMatch(password);
    return hasMinLen && hasLetter && hasDigit && hasSymbol;
  }

  Future<void> _continueAsGuest() async {
    try {
      await FirebaseAuth.instance.signInAnonymously();
    } catch (e) {
      setState(() {
        error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: UIPalette.backgroundGradient,
        ),
        child: Stack(
          children: [
            Positioned(
              top: -60,
              right: -20,
              child: _GlowCircle(color: UIPalette.primary.withValues(alpha: 0.16)),
            ),
            Positioned(
              bottom: -80,
              left: -30,
              child: _GlowCircle(color: UIPalette.accent.withValues(alpha: 0.14)),
            ),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Card(
                    elevation: 0,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: UIPalette.glassGradient,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.6),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: UIPalette.primary.withValues(alpha: 0.08),
                            blurRadius: 26,
                            offset: const Offset(0, 16),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(13),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: [
                                      UIPalette.primary.withValues(alpha: 0.9),
                                      UIPalette.accent.withValues(alpha: 0.88),
                                    ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: UIPalette.primary.withValues(
                                        alpha: 0.32,
                                      ),
                                      blurRadius: 22,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.graphic_eq_rounded,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "VoiceMate",
                                      style: TextStyle(
                                        fontSize: 21,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const ThemeToggleAction(),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  UIPalette.primary.withValues(alpha: 0.12),
                                  UIPalette.accent.withValues(alpha: 0.08),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: UIPalette.primary.withValues(alpha: 0.16),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: UIPalette.primary.withValues(
                                          alpha: 0.15,
                                        ),
                                        blurRadius: 18,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.mic_rounded,
                                    color: UIPalette.primary,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Belajar bahasa inggris menjadi lebih mudah dengan VoicemMate",
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 16,
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        "Mode tamu tersedia, progres tersimpan, dan contoh suara jernih.",
                                        style: TextStyle(
                                          color: UIPalette.textMuted,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: UIPalette.surfaceDarker.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: UIPalette.primary.withValues(alpha: 0.16),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _ToggleChip(
                                    active: isLogin,
                                    label: "Masuk",
                                    icon: Icons.login_rounded,
                                    onTap: () {
                                      if (!isLogin) {
                                        setState(() {
                                          isLogin = true;
                                          error = "";
                                        });
                                      }
                                    },
                                  ),
                                ),
                                Expanded(
                                  child: _ToggleChip(
                                    active: !isLogin,
                                    label: "Buat akun",
                                    icon: Icons.person_add_alt_1,
                                    onTap: () {
                                      if (isLogin) {
                                        setState(() {
                                          isLogin = false;
                                          error = "";
                                        });
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (!isLogin) ...[
                            TextField(
                              controller: nameController,
                              decoration: const InputDecoration(
                                labelText: "Nama lengkap",
                                prefixIcon: Icon(Icons.person_outline),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          TextField(
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              labelText: "Email",
                              prefixIcon: Icon(Icons.email_outlined),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: passwordController,
                            decoration: InputDecoration(
                              labelText: "Password",
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                ),
                                onPressed: () {
                                  setState(() {
                                    obscurePassword = !obscurePassword;
                                  });
                                },
                              ),
                            ),
                            obscureText: obscurePassword,
                          ),
                          const SizedBox(height: 14),
                          const Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              _MiniBadge(
                                icon: Icons.flash_on_outlined,
                                label: "Skoring realtime",
                              ),
                              _MiniBadge(
                                icon: Icons.headphones,
                                label: "Contoh audio jernih",
                              ),
                              _MiniBadge(
                                icon: Icons.brightness_low,
                                label: "UI Frendly",
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: submit,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    isLogin
                                        ? Icons.login_rounded
                                        : Icons.rocket_launch_outlined,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(isLogin ? "Masuk" : "Buat akun"),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Center(
                            child: TextButton(
                              onPressed: _continueAsGuest,
                              child: const Text(
                                "Lanjut sebagai tamu",
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Center(
                            child: TextButton(
                              onPressed: () {
                                setState(() {
                                  isLogin = !isLogin;
                                  error = "";
                                });
                              },
                              child: Text(
                                isLogin
                                    ? "Belum punya akun? Buat akun"
                                    : "Sudah punya akun? Masuk",
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: UIPalette.textMuted,
                                ),
                              ),
                            ),
                          ),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            child: error.isEmpty
                                ? const SizedBox.shrink()
                                : Padding(
                                    padding: const EdgeInsets.only(
                                      top: 10,
                                      bottom: 4,
                                    ),
                                    child: Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.red.withValues(alpha: 0.08),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        error,
                                        style: const TextStyle(
                                          color: Colors.red,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  final Color color;

  const _GlowCircle({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      height: 220,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(
            color: color,
            blurRadius: 120,
            spreadRadius: 10,
          ),
        ],
      ),
    );
  }
}

class _ToggleChip extends StatelessWidget {
  final bool active;
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _ToggleChip({
    required this.active,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        decoration: BoxDecoration(
          color:
              active ? UIPalette.primary.withValues(alpha: 0.16) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active
                ? UIPalette.primary.withValues(alpha: 0.4)
                : UIPalette.textMuted.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: active ? UIPalette.primary : UIPalette.textMuted,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: active ? UIPalette.primary : UIPalette.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MiniBadge({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: UIPalette.surfaceDarker.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: UIPalette.primary.withValues(alpha: 0.16),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: UIPalette.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: UIPalette.textMain,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
