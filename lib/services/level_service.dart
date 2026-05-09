// Fungsi: Hitung level berdasarkan total latihan dan progres ke level berikutnya.
// Koneksi: ProgressScreen, PracticeScreen, TrainingPathScreen.

class LevelService {
  static const List<int> thresholds = [
    0, // Level 1
    5, // Level 2
    15, // Level 3
    30, // Level 4
    50, // Level 5
  ];

  static int calculateLevel(int totalPractice) {
    for (int i = thresholds.length - 1; i >= 0; i--) {
      if (totalPractice >= thresholds[i]) {
        return i + 1;
      }
    }
    return 1;
  }

  static String levelName(int level) {
    switch (level) {
      case 1:
        return "Beginner";
      case 2:
        return "Elementary";
      case 3:
        return "Intermediate";
      case 4:
        return "Advanced";
      case 5:
        return "Fluent";
      default:
        return "Beginner";
    }
  }

  static double progressToNextLevel(int totalPractice) {
    final level = calculateLevel(totalPractice);

    if (level >= thresholds.length) return 1.0;

    final current = thresholds[level - 1];
    final next = thresholds[level];

    return ((totalPractice - current) / (next - current)).clamp(0.0, 1.0);
  }
}
