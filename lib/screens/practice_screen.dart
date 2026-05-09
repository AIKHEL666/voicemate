// Fungsi: Latihan bicara dengan STT/TTS, skoring, analisis kata, tips AI, simpan progres.
// Koneksi: SpeechToText, FlutterTts, ProgressService, StreakService, BadgeService, LevelService, TrainingPathService, AiFeedbackService, AiCoachService, WordAnalysisService, UI widgets.

import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../models/achievement_badge.dart';
import '../services/ai_coach_service.dart';
import '../services/ai_feedback_service.dart';
import '../services/badge_service.dart';
import '../services/level_service.dart';
import '../services/progress_service.dart';
import '../services/training_service.dart';
import '../services/streak_service.dart';
import '../services/word_analysis_service.dart';
import '../utils/ui_palette.dart';
import '../widgets/badge_unlock_dialog.dart';
import '../widgets/theme_toggle.dart';
import '../widgets/level_up_dialog.dart';
import '../widgets/welcome_header.dart';

class PracticeScreen extends StatefulWidget {
  final String customSentence;
  final bool sequenceMode;
  final int startIndex;

  const PracticeScreen({
    super.key,
    required this.customSentence,
    this.sequenceMode = false,
    this.startIndex = 0,
  });

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen>
    with SingleTickerProviderStateMixin {
  final SpeechToText _speech = SpeechToText();
  final FlutterTts _tts = FlutterTts();
  bool _speechAvailable = false;
  bool _ttsReady = false;

  bool isListening = false;
  bool isFinished = false;
  String spokenText = '';
  String? errorText;
  String? ttsError;
  double? score;
  late int _levelBefore;
  final ProgressService _progressService = ProgressService();
  List<WordAnalysis>? _wordAnalysis;
  List<AiCoachFeedback>? _coachTips;
  String? _aiFeedback;
  bool _aiLoading = false;
  List<TrainingPathItem>? _pathItems;
  int _pathIndex = 0;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnim;

  String get _currentSentence {
    if (widget.sequenceMode && _pathItems != null && _pathItems!.isNotEmpty) {
      return _pathItems![_pathIndex].sentence;
    }
    return widget.customSentence;
  }

  String get _currentTitle {
    if (widget.sequenceMode && _pathItems != null && _pathItems!.isNotEmpty) {
      return _pathItems![_pathIndex].title;
    }
    return "Latihan Bicara";
  }

  @override
  void initState() {
    super.initState();
    if (widget.sequenceMode) {
      _pathItems = TrainingPathService.getTrainingPath();
      if (_pathItems!.isNotEmpty) {
        final unlocked = _progressService.maxUnlockedPath;
        _pathIndex = widget.startIndex
            .clamp(0, unlocked.clamp(0, _pathItems!.length - 1));
      }
    }
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _pulseAnim = Tween<double>(begin: 0.9, end: 1.2).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );
    _levelBefore = LevelService.calculateLevel(_progressService.totalPractice);
    _initSpeech();
    _initTts();
  }

  Future<void> _initSpeech() async {
    final available = await _speech.initialize(
      onError: (err) {
        setState(() => errorText = err.errorMsg);
      },
      onStatus: (status) {
        if (status == 'notListening' && isListening) {
          setState(() => isListening = false);
        }
      },
    );
    setState(() => _speechAvailable = available);
  }

  @override
  void dispose() {
    _speech.stop();
    _tts.stop();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _initTts() async {
    setState(() {
      _ttsReady = false;
      ttsError = null;
    });
    try {
      final langs = await _tts.getLanguages;
      String? chosen;
      if (langs.contains('en-US')) {
        chosen = 'en-US';
      } else if (langs.contains('en_US')) {
        chosen = 'en_US';
      } else if (langs.isNotEmpty) {
        chosen = langs.first;
      }
      if (chosen != null) {
        await _tts.setLanguage(chosen);
      }
      await _tts.setSpeechRate(0.2); // lebih pelan agar mudah diikuti
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      await _tts.awaitSpeakCompletion(true);
      setState(() {
        _ttsReady = true;
        ttsError = null;
      });
    } catch (e) {
      setState(() {
        ttsError = "TTS tidak tersedia: $e";
      });
    }
  }

  void startListening() {
    if (!_speechAvailable) {
      setState(() {
        errorText = "Mic belum diizinkan atau tidak tersedia.";
      });
      return;
    }

    setState(() {
      isListening = true;
      isFinished = false;
      spokenText = '';
      errorText = null;
      score = null;
    });
    _pulseController.repeat(reverse: true);

    final listenOptions = SpeechListenOptions(
      listenMode: ListenMode.dictation,
      partialResults: true,
    );

    Future<void> startAttempt() async {
      final started = await _speech.listen(
        onResult: _onSpeechResult,
        pauseFor: const Duration(seconds: 4),
        listenFor: const Duration(seconds: 20),
        listenOptions: listenOptions,
      );

      if (!started) {
        await _speech.stop();
        await Future.delayed(const Duration(milliseconds: 200));
        final retry = await _speech.listen(
          onResult: _onSpeechResult,
          pauseFor: const Duration(seconds: 4),
          listenFor: const Duration(seconds: 20),
          listenOptions: listenOptions,
        );
        if (!retry) {
          setState(() {
            isListening = false;
            errorText =
                "Mic gagal mulai. Coba cek izin mic atau ulangi beberapa detik lagi.";
          });
        }
      }
    }

    startAttempt();
  }

  void stopListening() {
    _speech.stop();
    setState(() {
      isListening = false;
    });
    _pulseController.stop();
  }

  Future<void> _speakExample() async {
    if (!_ttsReady) {
      await _initTts();
      if (!_ttsReady) {
        setState(() {
          ttsError ??=
              "Suara contoh belum siap. Coba lagi atau cek pengaturan TTS di perangkat.";
        });
        return;
      }
    }
    try {
      await _speech.stop();
      await _tts.stop();
      await _tts.speak(_currentSentence);
    } catch (e) {
      setState(() {
        ttsError = "Gagal memutar contoh: $e";
      });
    }
  }

  Future<void> _fetchAiFeedback({
    required String target,
    required String spoken,
    required int score,
  }) async {
    final service = AiFeedbackService();
    try {
      final feedback = await service.getFeedback(
          target: target, spoken: spoken, score: score);
      if (!mounted) return;
      setState(() {
        _aiFeedback = feedback;
        _aiLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _aiFeedback = "Gagal mengambil feedback AI: $e";
        _aiLoading = false;
      });
    }
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    setState(() {
      spokenText = result.recognizedWords;
      isFinished = result.finalResult;
      if (result.finalResult) {
        isListening = false;
        _pulseController.stop();

        final calculatedScore = _calculateScore(_currentSentence, spokenText);
        score = calculatedScore;
        _wordAnalysis = analyzeWords(
          target: _currentSentence,
          spoken: spokenText,
        );
        _coachTips = AiCoachService.analyze(
          target: _currentSentence,
          spoken: spokenText,
        );
        _aiFeedback = null;
        _aiLoading = true;
        Future.microtask(() => _fetchAiFeedback(
              target: _currentSentence,
              spoken: spokenText,
              score: calculatedScore.toInt(),
            ));

        _progressService.savePracticeResult(
          sentence: _currentSentence,
          spoken: spokenText,
          score: calculatedScore,
        );
        StreakService.registerPractice();
        final newBadges = BadgeService.checkNewBadges(
          totalPractice: _progressService.totalPractice,
          averageScore: _progressService.averageScore,
        );

        final newLevel =
            LevelService.calculateLevel(_progressService.totalPractice);
        if (newLevel > _levelBefore) {
          _levelBefore = newLevel;
          Future.microtask(() {
            showDialog(
              context: context,
              builder: (_) => LevelUpDialog(
                level: newLevel,
                levelName: LevelService.levelName(newLevel),
              ),
            );
          });
        }
        if (widget.sequenceMode && _passed) {
          _progressService.unlockPathLevel(_pathIndex + 1);
        }
        if (newBadges.isNotEmpty) {
          Future.microtask(() => _showBadgeDialogs(newBadges));
        }
      }
    });
  }

  double _calculateScore(String target, String spoken) {
    final normTarget = _normalizeWords(target).join(' ');
    final normSpoken = _normalizeWords(spoken).join(' ');

    if (normTarget.isEmpty || normSpoken.isEmpty) return 0;

    final sim = _similarity(normTarget, normSpoken);

    if (sim >= 0.9) return 100;
    if (sim >= 0.75) return 75;
    if (sim >= 0.5) return 50;
    if (sim >= 0.3) return 30;
    return 0;
  }

  List<String> _normalizeWords(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
  }

  double _similarity(String a, String b) {
    if (a == b) return 1.0;
    final dist = _levenshtein(a, b);
    final maxLen = a.length > b.length ? a.length : b.length;
    if (maxLen == 0) return 0;
    return 1 - dist / maxLen;
  }

  int _levenshtein(String s, String t) {
    final m = s.length;
    final n = t.length;
    if (m == 0) return n;
    if (n == 0) return m;

    List<int> prev = List<int>.generate(n + 1, (i) => i);
    List<int> curr = List<int>.filled(n + 1, 0);

    for (int i = 1; i <= m; i++) {
      curr[0] = i;
      for (int j = 1; j <= n; j++) {
        final cost = s.codeUnitAt(i - 1) == t.codeUnitAt(j - 1) ? 0 : 1;
        curr[j] = [
          curr[j - 1] + 1, // insertion
          prev[j] + 1, // deletion
          prev[j - 1] + cost, // substitution
        ].reduce((a, b) => a < b ? a : b);
      }
      final temp = prev;
      prev = curr;
      curr = temp;
    }

    return prev[n];
  }

  Future<void> _showBadgeDialogs(List<AchievementBadge> badges) async {
    for (final badge in badges) {
      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (_) => BadgeUnlockDialog(badge: badge),
      );
    }
  }

  bool get _passed => (score ?? 0) >= 75;

  bool get _hasNextSentence {
    if (!widget.sequenceMode || _pathItems == null) return false;
    return _pathIndex < _pathItems!.length - 1;
  }

  void _resetForNextSentence(int nextIndex) {
    setState(() {
      _pathIndex = nextIndex;
      spokenText = '';
      isFinished = false;
      isListening = false;
      errorText = null;
      score = null;
      _wordAnalysis = null;
      _coachTips = null;
    });
  }

  void _goToNextSentence() {
    if (!widget.sequenceMode || !_passed) return;
    if (_hasNextSentence) {
      _resetForNextSentence(_pathIndex + 1);
    } else {
      // sudah terakhir: ulangi level terakhir
      _resetForNextSentence(_pathIndex);
    }
  }

  void _goToPreviousSentence() {
    if (!widget.sequenceMode) return;
    if (_pathIndex > 0) {
      _resetForNextSentence(_pathIndex - 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool showResult = spokenText.isNotEmpty;
    final Color neutral = Theme.of(context).colorScheme.onSurface;
    final Color micBase = Colors.black.withValues(alpha: 0.86);
    final Color micGradientEnd = Colors.black.withValues(alpha: 0.62);
    final Color muted =
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.65);

    return Scaffold(
      appBar: AppBar(
        title: Text(_currentTitle),
        actions: const [ThemeToggleAction()],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: UIPalette.backgroundGradient,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const WelcomeHeader(),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF111827),
                        Color(0xFF1F2937),
                        Color(0xFF0F172A),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 18,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isListening
                                      ? Icons.hearing
                                      : Icons.check_circle_outline,
                                  size: 18,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  isListening ? "Mendengarkan" : "Siap",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          Text(
                            isFinished ? "Sesi selesai" : "Santai saja",
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        "Ucapkan kalimat ini",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _currentSentence,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          height: 1.3,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.volume_up_outlined),
                    onPressed: _speakExample,
                    label: const Text("Dengarkan contoh"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: neutral,
                      side: BorderSide(color: neutral.withValues(alpha: 0.3)),
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 12,
                      ),
                    ),
                  ),
                ),
                if (ttsError != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    ttsError!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ],
                const SizedBox(height: 16),
                Center(
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: isListening ? stopListening : startListening,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            if (isListening)
                              AnimatedBuilder(
                                animation: _pulseAnim,
                                builder: (context, child) => Transform.scale(
                                  scale: _pulseAnim.value,
                                  child: Container(
                                    width: 130,
                                    height: 130,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color:
                                          Colors.black.withValues(alpha: 0.12),
                                    ),
                                  ),
                                ),
                              ),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              width: 110,
                              height: 110,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [micBase, micGradientEnd],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.28),
                                    blurRadius: 20,
                                    offset: const Offset(0, 12),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Icon(
                                  isListening ? Icons.stop : Icons.mic_none,
                                  color: Colors.white,
                                  size: 36,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        isListening
                            ? "Tekan untuk berhenti"
                            : "Tekan untuk mulai mendengar",
                        style: TextStyle(color: muted),
                      ),
                      if (errorText != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          errorText!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                if (showResult)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Hasil ucap:",
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            spokenText,
                            style: const TextStyle(
                              fontSize: 16,
                              height: 1.4,
                            ),
                          ),
                          if (score != null) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: UIPalette.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                "Skor: ${score!.toStringAsFixed(0)}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: UIPalette.primary,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(
                                Icons.local_fire_department_outlined,
                                color: Colors.orange,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                "Streak: ${StreakService.streak} hari",
                                style: TextStyle(
                                  color: muted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          if (_wordAnalysis != null &&
                              _wordAnalysis!.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            const Text(
                              "Akurasi per kata",
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _wordAnalysis!
                                  .map(
                                    (w) => Chip(
                                      label: Text(
                                        "${w.word} • ${(w.score * 100).toStringAsFixed(0)}%",
                                      ),
                                      backgroundColor: w.score >= 0.75
                                          ? Colors.green.withValues(alpha: 0.12)
                                          : w.score >= 0.5
                                              ? Colors.orange
                                                  .withValues(alpha: 0.12)
                                              : Colors.red
                                                  .withValues(alpha: 0.12),
                                      labelStyle: TextStyle(
                                        color: w.score >= 0.75
                                            ? Colors.green[800]
                                            : w.score >= 0.5
                                                ? Colors.orange[800]
                                                : Colors.red[800],
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                          if (_coachTips != null && _coachTips!.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            const Text(
                              "Kata yang perlu diperjelas",
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ..._coachTips!.map(
                              (tip) => Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(Icons.record_voice_over,
                                        size: 18, color: UIPalette.primary),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        "${tip.word}: ${tip.advice}",
                                        style: const TextStyle(height: 1.3),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (_aiLoading) ...[
                              const Row(
                                children: [
                                  SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  ),
                                  SizedBox(width: 8),
                                  Text("Mengambil feedback AI..."),
                                ],
                              ),
                            ] else if (_aiFeedback != null) ...[
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color:
                                      UIPalette.primary.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  _aiFeedback!,
                                  style: const TextStyle(height: 1.4),
                                ),
                              ),
                            ],
                          ],
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                if (isFinished)
                  SizedBox(
                    width: double.infinity,
                    child: widget.sequenceMode
                        ? Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: _pathIndex > 0
                                      ? _goToPreviousSentence
                                      : null,
                                  child: const Text("Kembali"),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: _passed ? _goToNextSentence : null,
                                  child: Text(
                                    _hasNextSentence
                                        ? "Lanjut ke Lv ${_pathIndex + 2}"
                                        : "Ulangi akhir",
                                  ),
                                ),
                              ),
                            ],
                          )
                        : ElevatedButton(
                            onPressed: () {
                              final navigator = Navigator.of(context);
                              if (navigator.canPop()) {
                                navigator.pop();
                              } else {
                                setState(() {
                                  isFinished = false;
                                  spokenText = '';
                                });
                              }
                            },
                            child: const Text("Lanjut"),
                          ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
