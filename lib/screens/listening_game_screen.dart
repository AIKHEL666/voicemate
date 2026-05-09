// Fungsi: Game listening; putar prompt/options via TTS, pilih jawaban, tampilkan hasil dan hint.
// Koneksi: ListeningGameService, FlutterTts, UIPalette, ThemeToggleAction, WelcomeHeader.

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../services/listening_game_service.dart';
import '../utils/ui_palette.dart';
import '../widgets/theme_toggle.dart';
import '../widgets/welcome_header.dart';

class ListeningGameScreen extends StatefulWidget {
  const ListeningGameScreen({super.key});

  @override
  State<ListeningGameScreen> createState() => _ListeningGameScreenState();
}

class _ListeningGameScreenState extends State<ListeningGameScreen> {
  final FlutterTts _tts = FlutterTts();
  late final List<ListeningChallenge> _challenges;
  bool _ttsReady = false;
  String? _ttsError;
  int _currentIndex = 0;
  int? _selectedIndex;
  bool? _isCorrect;
  bool _isSpeaking = false;
  bool _hasConfirmed = false;

  ListeningChallenge get _current => _challenges[_currentIndex];

  @override
  void initState() {
    super.initState();
    _challenges = ListeningGameService.getChallenges();
    _initTts();
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  Future<void> _initTts() async {
    try {
      await _tts.setEngine('com.google.android.tts');
      final langs = await _tts.getLanguages;
      if (langs.contains('en-US')) {
        await _tts.setLanguage('en-US');
      } else if (langs.isNotEmpty) {
        await _tts.setLanguage(langs.first);
      }
      await _tts.setSpeechRate(0.7); // pelankan contoh agar lebih mudah didengar
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      await _tts.awaitSpeakCompletion(true);
      if (mounted) {
        setState(() {
          _ttsReady = true;
          _ttsError = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _ttsError = "Text-to-speech belum siap: $e";
        });
      }
    }
  }

  Future<void> _playOption(int index) async {
    if (!_ttsReady) {
      setState(() {
        _ttsError ??=
            "Text-to-speech belum siap. Coba ulangi beberapa detik lagi.";
      });
      return;
    }

    setState(() => _isSpeaking = true);
    try {
      await _tts.stop();
      await _tts.speak(_current.options[index]);
    } catch (e) {
      setState(() => _ttsError = "Gagal memutar audio: $e");
    } finally {
      if (mounted) setState(() => _isSpeaking = false);
    }
  }

  Future<void> _playPrompt() async {
    if (!_ttsReady) {
      setState(() {
        _ttsError ??=
            "Text-to-speech belum siap. Coba ulangi beberapa detik lagi.";
      });
      return;
    }
    setState(() => _isSpeaking = true);
    try {
      await _tts.stop();
      await _tts.speak(_current.prompt);
    } catch (e) {
      setState(() => _ttsError = "Gagal memutar audio: $e");
    } finally {
      if (mounted) setState(() => _isSpeaking = false);
    }
  }

  void _selectOption(int index) {
    setState(() {
      _selectedIndex = index;
      _isCorrect = null;
      _hasConfirmed = false;
    });
  }

  void _nextChallenge() {
    setState(() {
      _selectedIndex = null;
      _isCorrect = null;
      _hasConfirmed = false;
      _currentIndex = (_currentIndex + 1) % _challenges.length;
    });
    _tts.stop();
  }

  @override
  Widget build(BuildContext context) {
    final showResult = _hasConfirmed;
    final progress = (_currentIndex + 1) / _challenges.length;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text("Listening Game"),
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
              children: [
                const WelcomeHeader(),
                const SizedBox(height: 14),
                _CoachCard(
                  title: _current.prompt,
                  subtitle: _current.promptAsAudio
                      ? "Dengarkan audio lalu pilih kata yang benar"
                      : "Pilih audio yang sesuai",
                  progress: progress,
                  stepLabel:
                      "${_currentIndex + 1} / ${_challenges.length} round",
                ),
                const SizedBox(height: 18),
                if (_ttsError != null) ...[
                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _ttsError!,
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Row(
                  children: [
                    Expanded(
                      child: _buildOptionCard(
                        index: 0,
                        label: "1",
                        showSpeaker: true,
                        showText: false,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildOptionCard(
                        index: 1,
                        label: "2",
                        showSpeaker: true,
                        showText: false,
                      ),
                    ),
                  ],
                ),
                if (_current.promptAsAudio) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: Icon(
                        _isSpeaking
                            ? Icons.graphic_eq
                            : Icons.volume_up_outlined,
                      ),
                      onPressed: _playPrompt,
                      label: const Text("Putar audio"),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: UIPalette.primary,
                        side: BorderSide(
                          color: UIPalette.primary.withValues(alpha: 0.3),
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: UIPalette.primary.withValues(alpha: 0.1),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            showResult
                                ? (_isCorrect ?? false
                                    ? Icons.check_circle
                                    : Icons.error_outline)
                                : Icons.question_answer_outlined,
                            color: showResult
                                ? (_isCorrect ?? false
                                    ? Colors.green
                                    : Colors.red)
                                : UIPalette.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            showResult
                                ? (_isCorrect ?? false
                                    ? "Jawaban benar"
                                    : "Jawaban salah")
                                : "Pilih salah satu audio lalu konfirmasi",
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        showResult
                            ? _current.hint
                            : "Dengarkan kedua audio, pilih mana yang terdengar benar.",
                        style: const TextStyle(
                          color: UIPalette.textMuted,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _selectedIndex != null
                            ? () {
                                setState(() {
                                  _isCorrect =
                                      _selectedIndex == _current.correctIndex;
                                  _hasConfirmed = true;
                                });
                              }
                            : null,
                        child: const Text("Konfirmasi"),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed:
                            (showResult && (_isCorrect ?? false)) ? _nextChallenge : null,
                        child: Text(
                          _currentIndex == _challenges.length - 1
                              ? "Ulang dari awal"
                              : "Soal berikut",
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _isSpeaking
                      ? "Memainkan audio..."
                      : "Ketuk ikon speaker untuk memutar audio.",
                  style: const TextStyle(color: UIPalette.textMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required int index,
    required String label,
    bool showSpeaker = true,
    bool showText = true,
  }) {
    final bool isSelected = _selectedIndex == index;
    final bool isAnswer = _current.correctIndex == index;
    final bool showResult = _hasConfirmed;

    Color borderColor = Colors.transparent;
    if (showResult && isSelected) {
      borderColor = isAnswer ? Colors.green : Colors.red;
    } else if (isSelected) {
      borderColor = UIPalette.primary.withValues(alpha: 0.8);
    }

    return GestureDetector(
      onTap: () {
        _playOption(index);
        _selectOption(index);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor, width: 1.6),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: UIPalette.primary.withValues(alpha: 0.12),
              child: Text(
                label,
                style: const TextStyle(
                  color: UIPalette.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 18),
            if (showSpeaker) ...[
              Center(
                child: Icon(
                  Icons.volume_up_outlined,
                  size: 36,
                  color: showResult
                      ? (isAnswer ? Colors.green : Colors.red)
                      : UIPalette.textMain,
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (showText)
              Center(
                child: Text(
                  _current.options[index],
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: UIPalette.textMuted,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CoachCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final double progress;
  final String stepLabel;

  const _CoachCard({
    required this.title,
    required this.subtitle,
    required this.progress,
    required this.stepLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF111827),
            Color(0xFF1F2937),
            Color(0xFF0F172A),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 14,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Listening Game",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.hearing, color: Colors.white, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      stepLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
            ),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 22,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.12),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
