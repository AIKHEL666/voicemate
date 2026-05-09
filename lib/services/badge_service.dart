// Fungsi: Definisi badge dan cek unlock berdasarkan total latihan dan rata-rata skor.
// Koneksi: PracticeScreen (tampilkan badge), models/achievement_badge.dart.

import '../models/achievement_badge.dart';

class BadgeService {
//ALL BADGE
  static const List<AchievementBadge> allBadges = [
    AchievementBadge(
      id: 'first_practice',
      title: 'First Step',
      description: 'Complete your first practice',
      icon: '🎤',
    ),
    AchievementBadge(
      id: 'five_practice',
      title: 'Getting Serious',
      description: 'Complete 5 practices',
      icon: '🔥',
    ),
    AchievementBadge(
      id: 'high_score',
      title: 'Sharp Tongue',
      description: 'Get an average score above 90',
      icon: '🏆',
    ),
  ];

  /// Badge yang sudah terbuka
  static final Set<String> _unlockedIds = {};

  /// Cek badge baru
  static List<AchievementBadge> checkNewBadges({
    required int totalPractice,
    required double averageScore,
  }) {
    final List<AchievementBadge> unlocked = [];

    for (final badge in allBadges) {
      if (_unlockedIds.contains(badge.id)) continue;

      bool eligible = false;

      switch (badge.id) {
        case 'first_practice':
          eligible = totalPractice >= 1;
          break;
        case 'five_practice':
          eligible = totalPractice >= 5;
          break;
        case 'high_score':
          eligible = averageScore >= 90;
          break;
      }

      if (eligible) {
        _unlockedIds.add(badge.id);
        unlocked.add(badge);
      }
    }

    return unlocked;
  }
}
