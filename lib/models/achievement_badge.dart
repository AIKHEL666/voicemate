// Fungsi: Model data badge (id, title, description, icon).
// Koneksi: BadgeService, BadgeUnlockDialog.

class AchievementBadge {
  final String id;
  final String title;
  final String description;
  final String icon;

  const AchievementBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
  });
}
