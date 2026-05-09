// Fungsi: Hitung streak harian berdasarkan tanggal latihan terakhir.
// Koneksi: PracticeScreen (menampilkan streak).

class StreakService {
  static DateTime? _lastPracticeDate;
  static int _currentStreak = 0;

  static int get streak => _currentStreak;

  static void registerPractice() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    if (_lastPracticeDate == null) {
      _currentStreak = 1;
    } else {
      final last = DateTime(
        _lastPracticeDate!.year,
        _lastPracticeDate!.month,
        _lastPracticeDate!.day,
      );

      final difference = today.difference(last).inDays;

      if (difference == 1) {
        _currentStreak += 1;
      } else if (difference > 1) {
        _currentStreak = 1;
      }
      // difference == 0 → latihan di hari yang sama, streak tidak berubah
    }

    _lastPracticeDate = today;
  }
}
