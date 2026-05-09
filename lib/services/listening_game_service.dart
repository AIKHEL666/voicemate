// Fungsi: Bank soal game listening (prompt, options, jawaban benar, hint, promptAsAudio).
// Koneksi: ListeningGameScreen.

class ListeningChallenge {
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String hint;
  final bool promptAsAudio;

  const ListeningChallenge({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.hint,
    this.promptAsAudio = false,
  });
}

class ListeningGameService {
  static List<ListeningChallenge> getChallenges() {
    return const [
      ListeningChallenge(
        prompt: "flight",
        options: ["flight", "fright"],
        correctIndex: 0,
        hint: "Fokus pada /l/ versus /r/ di awal kata.",
      ),
      ListeningChallenge(
        prompt: "beach",
        options: ["beach", "bitch"],
        correctIndex: 0,
        hint: "Bedakan vokal panjang 'ee' dengan vokal pendek 'i'.",
      ),
      ListeningChallenge(
        prompt: "ship",
        options: ["sheep", "ship"],
        correctIndex: 1,
        hint: "Bedakan vokal panjang 'ee' dan pendek 'i' dengan jelas.",
      ),
      ListeningChallenge(
        prompt: "tree",
        options: ["three", "tree"],
        correctIndex: 1,
        hint: "Perhatikan bunyi /θr/ dibanding /tr/ di awal.",
      ),
      ListeningChallenge(
        prompt: "clap",
        options: ["clap", "crab"],
        correctIndex: 0,
        hint: "Awali dengan konsonan /l/ yang jelas, bukan /r/.",
      ),
      // Stage dua: dengarkan audio prompt, pilih kata yang benar (teks)
      ListeningChallenge(
        prompt: "airport",
        options: ["airdrop", "airport"],
        correctIndex: 1,
        hint: "Dengarkan bunyi /pɔːrt/ di akhir, bukan /drɒp/.",
        promptAsAudio: true,
      ),
      ListeningChallenge(
        prompt: "desert",
        options: ["dessert", "desert"],
        correctIndex: 1,
        hint: "‘Desert’ (gurun) vokal lebih pendek, bukan /dɪˈzɜːrt/ seperti pencuci mulut.",
        promptAsAudio: true,
      ),
      ListeningChallenge(
        prompt: "beach",
        options: ["beach", "bitch"],
        correctIndex: 0,
        hint: "Vokal panjang /iː/ pada ‘beach’, bukan vokal pendek /ɪ/.",
        promptAsAudio: true,
      ),
    ];
  }
}
