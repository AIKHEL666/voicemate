// Fungsi: Profil & progres; logout, ganti nama/foto, tab Profile/Achievements/Leaderboard.
// Koneksi: FirebaseAuth, FirebaseStorage, ImagePicker, SharedPreferences, ProgressService, LevelService, LevelProgressBar, ThemeToggleAction.

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/level_service.dart';
import '../services/progress_service.dart';
import '../utils/ui_palette.dart';
import '../widgets/level_progress_bar.dart';
import '../widgets/theme_toggle.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({Key? key}) : super(key: key);

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  int _tabIndex = 0; // 0=Profile, 1=Achievements, 2=Leaderboard
  String? _localDisplayName;
  String? _localPhotoUrl;

  void _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
  }

  @override
  void initState() {
    super.initState();
    _loadLocalProfile();
  }

  Future<void> _loadLocalProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('profile_display_name_${user.uid}');
    final savedPhoto = prefs.getString('profile_photo_${user.uid}');
    setState(() {
      _localDisplayName = saved;
      _localPhotoUrl = savedPhoto;
    });
  }

  @override
  Widget build(BuildContext context) {
    final progressService = ProgressService();
    final level = LevelService.calculateLevel(progressService.totalPractice);
    final progress = LevelService.progressToNextLevel(
      progressService.totalPractice,
    );
    final user = FirebaseAuth.instance.currentUser;
    final displayName = _localDisplayName ??
        ((user?.displayName?.isNotEmpty ?? false)
            ? user!.displayName!
            : (user?.email != null ? user!.email!.split('@').first : "kamu"));
    final photoUrl = _localPhotoUrl ?? user?.photoURL;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: UIPalette.backgroundGradient,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF111827),
                        Color(0xFF1F2937),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.24),
                        blurRadius: 24,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              "Progress",
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const ThemeToggleAction(),
                          IconButton(
                            onPressed: () => _logout(context),
                            icon:
                                const Icon(Icons.logout, color: Colors.white),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              "Halo, $displayName",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => _showLevelDialog(level),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.28),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.fireplace_outlined,
                                      size: 16, color: Colors.white),
                                  const SizedBox(width: 6),
                                  Text(
                                    "Level ${LevelService.levelName(level)}",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(Icons.expand_more,
                                      size: 16, color: Colors.white),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Lanjut terus, progresmu tersimpan di sini.",
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _TabPill(
                        label: "PROFILE",
                        active: _tabIndex == 0,
                        onTap: () => setState(() => _tabIndex = 0),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _TabPill(
                        label: "ACHIEVEMENTS",
                        active: _tabIndex == 1,
                        onTap: () => setState(() => _tabIndex = 1),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _TabPill(
                        label: "LEADERBOARD",
                        active: _tabIndex == 2,
                        onTap: () => setState(() => _tabIndex = 2),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_tabIndex == 0)
                  _ProfileSection(
                    displayName: displayName,
                    level: level,
                    progress: progress,
                    progressService: progressService,
                    photoUrl: photoUrl,
                    onChangePhoto: _changePhoto,
                    onChangeName: _changeName,
                  )
                else if (_tabIndex == 1)
                  _AchievementsSection(
                    progressService: progressService,
                    level: level,
                  )
                else
                  _LeaderboardPlaceholder(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _changeName(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final controller = TextEditingController(
      text: user.displayName ?? user.email?.split('@').first ?? '',
    );
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah nama'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Nama tampilan',
                style: TextStyle(
                  color: UIPalette.textMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: controller,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Masukkan nama',
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        BorderSide(color: UIPalette.primary.withValues(alpha: 0.3)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        BorderSide(color: UIPalette.primary.withValues(alpha: 0.18)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        BorderSide(color: UIPalette.primary.withValues(alpha: 0.5)),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama tidak boleh kosong';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!(formKey.currentState?.validate() ?? false)) return;
              final newName = controller.text.trim();
              try {
                await user.updateDisplayName(newName);
                await FirebaseAuth.instance.currentUser?.reload();
                if (mounted) {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setString(
                    'profile_display_name_${user.uid}',
                    newName,
                  );
                  _localDisplayName = newName;
                  setState(() {});
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Nama diperbarui')),
                  );
                }
              } catch (e) {
                // Fallback: simpan lokal jika update Firebase gagal
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString(
                  'profile_display_name_${user.uid}',
                  newName,
                );
                if (mounted) {
                  _localDisplayName = newName;
                  setState(() {});
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                          'Gagal ke server, nama disimpan di perangkat ini'),
                    ),
                  );
                }
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _changePhoto() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    if (user.isAnonymous) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content:
                Text('Masuk dengan akun untuk mengunggah dan menyimpan foto.'),
          ),
        );
      }
      return;
    }
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    try {
      final bucket = Firebase.app().options.storageBucket;
      final storage = bucket != null
          ? FirebaseStorage.instanceFor(bucket: bucket)
          : FirebaseStorage.instance;
      final storageRef = storage
          .ref()
          .child('users')
          .child(user.uid)
          .child('profile.jpg');
      final data = await picked.readAsBytes();
      await storageRef.putData(
        data,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      final url = await storageRef.getDownloadURL();
      await user.updatePhotoURL(url);
      await user.reload();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_photo_${user.uid}', url);
      setState(() {
        _localPhotoUrl = url;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Foto profil diperbarui')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e is FirebaseException && e.code == 'unauthorized'
                  ? 'Gagal unggah: akses Storage ditolak. Pastikan akun sudah login dan aturan Storage mengizinkan path users/${user.uid}/profile.jpg.'
                  : 'Gagal unggah foto: $e',
            ),
          ),
        );
      }
    }
  }

  void _showLevelDialog(int currentLevel) {
    final totalPractice = ProgressService().totalPractice;
    showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          titlePadding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
          contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          actionsPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'Level & Target Latihan',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 4),
              Text(
                'Lihat target latihan untuk naik level berikutnya.',
                style: TextStyle(color: UIPalette.textMuted, fontSize: 12),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              children: List.generate(LevelService.thresholds.length, (index) {
                final levelNum = index + 1;
                final name = LevelService.levelName(levelNum);
                final target = LevelService.thresholds[index];
                final reached = totalPractice >= target;
                final isCurrent = levelNum == currentLevel;
                String subtitle;
                if (isCurrent) {
                  subtitle = "Level kamu sekarang.";
                } else if (reached) {
                  subtitle = "Sudah tercapai.";
                } else {
                  final need = (target - totalPractice).clamp(0, target);
                  subtitle = "Butuh $need latihan lagi.";
                }

                final Color accent = isCurrent
                    ? UIPalette.primary
                    : (reached ? UIPalette.accentSoft : UIPalette.textMuted);

                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? UIPalette.primary.withValues(alpha: 0.08)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: accent.withValues(alpha: isCurrent ? 0.4 : 0.2),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          reached ? Icons.check : Icons.flag,
                          color: accent,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  "Level $name",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: UIPalette.textMain,
                                  ),
                                ),
                                if (isCurrent) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: accent.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Text(
                                      "Kamu di sini",
                                      style: TextStyle(
                                        color: UIPalette.primary,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "Target total latihan: $target",
                              style: const TextStyle(
                                color: UIPalette.textMuted,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                subtitle,
                                textAlign: TextAlign.right,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: accent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }
}

class _ProfileSection extends StatelessWidget {
  final String displayName;
  final int level;
  final double progress;
  final ProgressService progressService;
  final String? photoUrl;
  final VoidCallback onChangePhoto;
  final void Function(BuildContext) onChangeName;

  const _ProfileSection({
    required this.displayName,
    required this.level,
    required this.progress,
    required this.progressService,
    required this.photoUrl,
    required this.onChangePhoto,
    required this.onChangeName,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardGradient = isDark
        ? const [
            Color(0xFF0F172A),
            Color(0xFF111827),
          ]
        : const [
            Colors.white,
            UIPalette.surface,
          ];
    final cardTextMain = isDark ? Colors.white : UIPalette.textMain;
    final cardTextMuted = isDark ? Colors.white70 : UIPalette.textMuted;
    final cameraBg =
        isDark ? Colors.black.withValues(alpha: 0.4) : Colors.white;

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: cardGradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: UIPalette.primary.withValues(alpha: 0.12),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: onChangePhoto,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: UIPalette.accent.withValues(alpha: 0.2),
                      backgroundImage:
                          photoUrl != null ? NetworkImage(photoUrl!) : null,
                      child: photoUrl == null
                          ? const Icon(
                              Icons.person,
                              color: UIPalette.primary,
                              size: 32,
                            )
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: cameraBg,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: UIPalette.primary.withValues(alpha: 0.3),
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          Icons.camera_alt_outlined,
                          size: 16,
                          color: cardTextMain,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            displayName,
                            style: TextStyle(
                              color: cardTextMain,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.edit,
                            size: 18,
                            color: UIPalette.textMuted,
                          ),
                          onPressed: () => onChangeName(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Level ${LevelService.levelName(level)}",
                      style: TextStyle(
                        color: cardTextMuted,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text("Plan", style: TextStyle(color: cardTextMuted)),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: UIPalette.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: UIPalette.primary.withValues(alpha: 0.18),
                            ),
                          ),
                          child: const Text(
                            "Free",
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        const Spacer(),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: UIPalette.primary.withValues(alpha: 0.6),
                            ),
                            foregroundColor: UIPalette.primary,
                          ),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: Colors.transparent,
                                elevation: 0,
                                behavior: SnackBarBehavior.floating,
                                content: const Center(
                                  child: Text(
                                    "Coming soon",
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                          child: const Text("Upgrade"),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
              const SizedBox(height: 14),
              Row(
            children: [
              Expanded(
                child: _GlassStat(
                  icon: Icons.stacked_line_chart,
                  label: "Latihan",
                  value: "${progressService.totalPractice}",
                  accent: const Color(0xFF60A5FA),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _GlassStat(
                  icon: Icons.bolt_outlined,
                  label: "Avg",
                  value: progressService.averageScore.toStringAsFixed(1),
                  accent: const Color(0xFFFBBF24),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _GlassStat(
                  icon: Icons.mic_none,
                  label: "Level",
                  value: LevelService.levelName(level),
                  accent: const Color(0xFFA78BFA),
                ),
              ),
            ],
          ),
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: UIPalette.primary.withValues(alpha: 0.1),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Next Milestone",
                style: TextStyle(
                  color: UIPalette.textMain,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    "${(progress * 100).toStringAsFixed(0)}%",
                    style: const TextStyle(
                      color: UIPalette.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    "Progress",
                    style: TextStyle(
                      color: UIPalette.textMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    LevelService.levelName(level + 1),
                    style: const TextStyle(
                      color: UIPalette.textMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LevelProgressBar(progress: progress),
              const SizedBox(height: 8),
              Text(
                "Menuju ${LevelService.levelName(level + 1)}",
                style: const TextStyle(
                  color: UIPalette.textMuted,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: UIPalette.primary.withValues(alpha: 0.1),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Riwayat Latihan",
                style: TextStyle(
                  color: UIPalette.textMain,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 10),
              if (progressService.history.isEmpty)
                const Text(
                  "Belum ada riwayat.",
                  style: TextStyle(
                    color: UIPalette.textMuted,
                    fontSize: 13,
                  ),
                )
              else
                Column(
                  children: progressService.history.reversed
                      .take(10)
                      .map(
                        (item) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: UIPalette.primary.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.mic_none,
                                  color: UIPalette.primary,
                                  size: 16,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.sentence,
                                      style: const TextStyle(
                                        color: UIPalette.textMain,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      "Skor: ${item.score.toStringAsFixed(0)}",
                                      style: const TextStyle(
                                        color: UIPalette.textMuted,
                                        fontSize: 12,
                                      ),
                                    ),
                                    if (item.spoken.isNotEmpty)
                                      Text(
                                        "Ucap: ${item.spoken}",
                                        style: const TextStyle(
                                          color: UIPalette.textMuted,
                                          fontSize: 12,
                                        ),
                                      ),
                                    Text(
                                      _formatTime(item.timestamp),
                                      style: const TextStyle(
                                        color: UIPalette.textMuted,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatTime(DateTime time) {
    final local = time.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return "$y-$m-$d $hh:$mm";
  }
}

class _AchievementsSection extends StatelessWidget {
  final ProgressService progressService;
  final int level;

  const _AchievementsSection({
    required this.progressService,
    required this.level,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: "Points",
                value: "${progressService.totalPractice}",
                icon: Icons.star_border_rounded,
                accent: const Color(0xFF44C2FF),
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      "Detail achievement coming soon",
                      textAlign: TextAlign.center,
                    ),
                    duration: Duration(seconds: 2),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                label: "Avg Score",
                value: progressService.averageScore.toStringAsFixed(1),
                icon: Icons.flash_on_outlined,
                accent: const Color(0xFFB05CFF),
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      "Detail achievement coming soon",
                      textAlign: TextAlign.center,
                    ),
                    duration: Duration(seconds: 2),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: "Current Level",
                value: LevelService.levelName(level),
                icon: Icons.emoji_events_outlined,
                accent: const Color(0xFFFFC94A),
                boldValue: true,
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      "Detail achievement coming soon",
                      textAlign: TextAlign.center,
                    ),
                    duration: Duration(seconds: 2),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                label: "Practice",
                value: "${progressService.totalPractice}",
                icon: Icons.mic_none,
                accent: const Color(0xFF6DD0A5),
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      "Detail achievement coming soon",
                      textAlign: TextAlign.center,
                    ),
                    duration: Duration(seconds: 2),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LeaderboardPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: UIPalette.primary.withValues(alpha: 0.1)),
      ),
      child: const Text(
        "Leaderboard akan hadir di update berikutnya.",
        style: TextStyle(
          color: UIPalette.textMain,
          fontSize: 14,
        ),
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _TabPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeText = isDark ? Colors.white : Colors.black;
    final inactiveText = isDark ? Colors.white70 : UIPalette.textMuted;
    final activeBorder = isDark
        ? Colors.white.withValues(alpha: 0.7)
        : Colors.black.withValues(alpha: 0.45);
    final inactiveBorder = isDark
        ? Colors.white.withValues(alpha: 0.35)
        : UIPalette.textMuted.withValues(alpha: 0.35);
    final activeBg = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.08);
    final inactiveBg =
        isDark ? Colors.white.withValues(alpha: 0.06) : Colors.white;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active ? activeBorder : inactiveBorder,
          ),
          color: active ? activeBg : inactiveBg,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: active ? activeText : inactiveText,
              fontWeight: FontWeight.w700,
              fontSize: 12,
              letterSpacing: 0.2,
            ),
            maxLines: 1,
            softWrap: false,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color accent;
  final bool boldValue;
  final VoidCallback? onTap;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
    this.boldValue = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            Colors.white.withValues(alpha: 0.9),
          ],
        ),
        border: Border.all(color: UIPalette.primary.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: accent, size: 18),
              ),
              const Spacer(),
              Text(
                value,
                style: TextStyle(
                  color: UIPalette.textMain,
                  fontWeight: boldValue ? FontWeight.w800 : FontWeight.w700,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              label,
              style: const TextStyle(
                color: UIPalette.textMuted,
                fontSize: 12.5,
              ),
              maxLines: 1,
              softWrap: false,
              textAlign: TextAlign.left,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return card;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: card,
      ),
    );
  }
}

class _GlassStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  const _GlassStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.92),
            Colors.white.withValues(alpha: 0.82),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.18)),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.16),
            blurRadius: 16,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: accent),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: const TextStyle(
                      color: UIPalette.textMain,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    softWrap: false,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    label,
                    style: TextStyle(
                      color: UIPalette.textMuted.withValues(alpha: 0.9),
                      fontSize: 11,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.fade,
                    softWrap: false,
                    textAlign: TextAlign.left,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
