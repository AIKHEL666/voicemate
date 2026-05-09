// Fungsi: Simpan total latihan, total skor, history, dan progres path ke SharedPreferences (singleton).
// Koneksi: Dipakai PracticeScreen, TrainingPathScreen, ProgressScreen, LevelService, BadgeService.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class PracticeResult {
  final String sentence;
  final String spoken;
  final double score;
  final DateTime timestamp;

  PracticeResult({
    required this.sentence,
    required this.spoken,
    required this.score,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() => {
        'sentence': sentence,
        'spoken': spoken,
        'score': score,
        'timestamp': timestamp.toIso8601String(),
      };

  static PracticeResult fromMap(Map<String, dynamic> map) {
    return PracticeResult(
      sentence: map['sentence'] as String? ?? '',
      spoken: map['spoken'] as String? ?? '',
      score: (map['score'] as num?)?.toDouble() ?? 0,
      timestamp: DateTime.tryParse(map['timestamp'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class ProgressService {
  // Singleton agar state konsisten di seluruh app.
  ProgressService._internal();
  static final ProgressService _instance = ProgressService._internal();
  factory ProgressService() => _instance;

  // ===============================
  // INTERNAL STATE
  // ===============================
  static const _totalPracticeKey = 'progress_total_practice';
  static const _totalScoreKey = 'progress_total_score';
  static const _historyKey = 'progress_history';
  static const _pathKey = 'progress_max_path';

  static int _totalPractice = 0;
  static double _totalScore = 0;
  static final List<PracticeResult> _history = [];
  static int _maxUnlockedPath = 0;
  static bool _loaded = false;

  // ===============================
  // INIT / PERSIST
  // ===============================
  static Future<void> ensureInitialized() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();

    _totalPractice = prefs.getInt(_totalPracticeKey) ?? 0;
    _totalScore = prefs.getDouble(_totalScoreKey) ?? 0;
    _maxUnlockedPath = prefs.getInt(_pathKey) ?? 0;

    final historyJson = prefs.getString(_historyKey);
    if (historyJson != null && historyJson.isNotEmpty) {
      try {
        final decoded = jsonDecode(historyJson) as List<dynamic>;
        _history
          ..clear()
          ..addAll(decoded
              .whereType<Map<String, dynamic>>()
              .map(PracticeResult.fromMap));
      } catch (_) {
        
        _history.clear();
      }
    }

    _loaded = true;
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_totalPracticeKey, _totalPractice);
    await prefs.setDouble(_totalScoreKey, _totalScore);
    await prefs.setInt(_pathKey, _maxUnlockedPath);
    final historyEncoded =
        jsonEncode(_history.map((e) => e.toMap()).toList(growable: false));
    await prefs.setString(_historyKey, historyEncoded);
  }

  // ===============================
  // GETTERS
  // ===============================
  int get totalPractice => _totalPractice;
  int get maxUnlockedPath => _maxUnlockedPath;

  double get averageScore {
    if (_totalPractice == 0) return 0;
    return _totalScore / _totalPractice;
  }

  List<PracticeResult> get history => List.unmodifiable(_history);

  // ===============================
  // SAVE PRACTICE RESULT
  // ===============================
  Future<void> savePracticeResult({
    required String sentence,
    required String spoken,
    required double score,
  }) async {
    _totalPractice++;
    _totalScore += score;

    _history.add(
      PracticeResult(
        sentence: sentence,
        spoken: spoken,
        score: score,
        timestamp: DateTime.now(),
      ),
    );

    //batas history mencegah tak terbatas
    if (_history.length > 50) {
      _history.removeAt(0);
    }

    await _persist();
  }

  // ===============================
  // PATH PROGRESSION (LOCK/UNLOCK)
  // ===============================
  Future<void> unlockPathLevel(int index) async {
    
    if (index > _maxUnlockedPath) {
      _maxUnlockedPath = index;
      await _persist();
    }
  }

  bool isPathUnlocked(int index) {
    return index <= _maxUnlockedPath;
  }

  // ===============================
  // RESET (OPTIONAL for DEBUG)
  // ===============================
  Future<void> resetProgress() async {
    _totalPractice = 0;
    _totalScore = 0;
    _history.clear();
    _maxUnlockedPath = 0;
    await _persist();
  }
}
