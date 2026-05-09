// Fungsi: Hitung kesamaan kata per posisi untuk skor per kata.
// Koneksi: PracticeScreen (analisis kata).

class WordAnalysis {
  final String word;
  final double score; // 0.0 - 1.0

  WordAnalysis(this.word, this.score);
}

double similarity(String a, String b) {
  a = a.toLowerCase();
  b = b.toLowerCase();

  int matches = 0;
  for (int i = 0; i < a.length && i < b.length; i++) {
    if (a[i] == b[i]) matches++;
  }

  return matches / a.length;
}

List<WordAnalysis> analyzeWords({
  required String target,
  required String spoken,
}) {
  final targetWords = target.split(" ");
  final spokenWords = spoken.split(" ");

  List<WordAnalysis> result = [];

  for (int i = 0; i < targetWords.length; i++) {
    final targetWord = targetWords[i];
    final spokenWord = i < spokenWords.length ? spokenWords[i] : "";

    final score = spokenWord.isEmpty ? 0.0 : similarity(targetWord, spokenWord);

    result.add(WordAnalysis(targetWord, score));
  }

  return result;
}
