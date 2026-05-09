// Fungsi: Beri saran kata yang belum terucap atau pujian jika semua terucap.
// Koneksi: PracticeScreen (tips kata).

class AiCoachFeedback {
  final String word;
  final String advice;

  AiCoachFeedback({
    required this.word,
    required this.advice,
  });
}

class AiCoachService {
  static List<AiCoachFeedback> analyze({
    required String target,
    required String spoken,
  }) {
    final targetWords = target.toLowerCase().split(" ");
    final spokenWords = spoken.toLowerCase().split(" ");

    final List<AiCoachFeedback> feedbacks = [];

    for (final word in targetWords) {
      if (!spokenWords.contains(word)) {
        feedbacks.add(
          AiCoachFeedback(
            word: word,
            advice:
                "Ucapkan kata '$word' lebih jelas. Perhatikan bunyi huruf dan penekanannya.",
          ),
        );
      }
  }

    if (feedbacks.isEmpty) {
      feedbacks.add(
        AiCoachFeedback(
          word: "Mantap!",
          advice: "Pelafalanmu sudah sangat jelas.",
        ),
      );
    }

    return feedbacks;
  }
}
