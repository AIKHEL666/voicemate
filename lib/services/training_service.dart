// Fungsi: Sediakan daftar statis TrainingPathItem (title, sentence, minLevel) untuk alur latihan.
// Koneksi: PracticeScreen (sequence mode), TrainingPathScreen.

class TrainingPathItem {
  final String title;
  final String sentence;
  final int minLevel;

  TrainingPathItem({
    required this.title,
    required this.sentence,
    required this.minLevel,
  });
}

class TrainingPathService {
  /// STATIC agar bisa dipanggil langsung
  static List<TrainingPathItem> getTrainingPath() {
    return [
      TrainingPathItem(
        title: "Basic Greeting",
        sentence: "Hello, how are you?",
        minLevel: 1,
      ),
      TrainingPathItem(
        title: "Daily Conversation",
        sentence: "I would like a cup of coffee please",
        minLevel: 2,
      ),
      TrainingPathItem(
        title: "Polite Request",
        sentence: "Can you help me with this task?",
        minLevel: 3,
      ),
      TrainingPathItem(
        title: "Pronunciation Focus",
        sentence: "I want to improve my English pronunciation",
        minLevel: 4,
      ),
      TrainingPathItem(
        title: "Advanced Sentence",
        sentence: "Consistency is the key to mastering pronunciation",
        minLevel: 5,
      ),
      TrainingPathItem(
        title: "Travel Check-in",
        sentence: "I have a reservation under the name John Smith",
        minLevel: 6,
      ),
      TrainingPathItem(
        title: "Asking Directions",
        sentence: "Excuse me, how do I get to the nearest subway station?",
        minLevel: 7,
      ),
      TrainingPathItem(
        title: "Clarification",
        sentence: "Could you please repeat that more slowly?",
        minLevel: 8,
      ),
      TrainingPathItem(
        title: "Ordering Food",
        sentence: "I will have the grilled salmon with a side salad",
        minLevel: 9,
      ),
      TrainingPathItem(
        title: "Making Plans",
        sentence: "Let’s meet tomorrow at three in the afternoon",
        minLevel: 10,
      ),
      TrainingPathItem(
        title: "Giving Opinions",
        sentence: "In my opinion, teamwork leads to better results",
        minLevel: 11,
      ),
      TrainingPathItem(
        title: "Professional Tone",
        sentence: "Thank you for your patience, I appreciate your feedback",
        minLevel: 12,
      ),
      TrainingPathItem(
        title: "Problem Solving",
        sentence: "We need to find a solution before the deadline",
        minLevel: 13,
      ),
      TrainingPathItem(
        title: "Customer Support",
        sentence: "I am sorry for the inconvenience, let me check that for you",
        minLevel: 14,
      ),
      TrainingPathItem(
        title: "Presentation Intro",
        sentence: "Today I will present our strategy for the next quarter",
        minLevel: 15,
      ),
      TrainingPathItem(
        title: "Storytelling",
        sentence: "When I was younger, I loved reading by the window",
        minLevel: 16,
      ),
      TrainingPathItem(
        title: "Negotiation",
        sentence: "Is there any flexibility on the price or delivery time?",
        minLevel: 17,
      ),
      TrainingPathItem(
        title: "Expressing Gratitude",
        sentence: "I am truly grateful for your support and kindness",
        minLevel: 18,
      ),
      TrainingPathItem(
        title: "Future Plans",
        sentence: "I am planning to pursue a master’s degree abroad next year",
        minLevel: 19,
      ),
      TrainingPathItem(
        title: "Confident Closing",
        sentence: "Thank you for listening, I look forward to your questions",
        minLevel: 20,
      ),
      TrainingPathItem(
        title: "Advanced Conversation",
        sentence: "Effective communication requires both clarity and empathy",
        minLevel: 21,
      ),
    ];
  }
}
