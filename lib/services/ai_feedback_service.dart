// Fungsi: Panggil Gemini API untuk feedback 1 kalimat pelafalan.
// Koneksi: PracticeScreen (feedback AI).

import 'dart:convert';

import 'package:http/http.dart' as http;

class AiFeedbackService {
  //API GEMINI
  static const String apiKey = 'AIzaSyCUgei1tliXtbE2QkuMQ0GW8XLjwr-1MB0';


  static const String _model = 'gemini-2.0-flash-001';

  Future<String> getFeedback({
    required String target,
    required String spoken,
    required int score,
  }) async {
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1/models/$_model:generateContent',
    );

    final prompt = """
Kamu adalah coach pelafalan Bahasa Inggris untuk penutur Indonesia.

Kalimat target:
"$target"

Kalimat diucapkan:
"$spoken"

Skor otomatis (0-100):
$score

Berikan SATU kalimat feedback singkat: sebutkan titik lemah utama (intonasi, tekanan suku kata, atau bunyi vokal/konsonan) dan beri saran praktis untuk memperbaiki.
""";

    final payload = {
      "contents": [
        {
          "parts": [
            {"text": prompt}
          ]
        }
      ],
      "generationConfig": {
        "temperature": 0.7,
        "maxOutputTokens": 120,
      }
    };

    try {
      final resp = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'x-goog-api-key': apiKey,
        },
        body: jsonEncode(payload),
      );

      if (resp.statusCode != 200) {
        return "Gagal mengambil feedback AI: ${resp.statusCode} ${resp.body}";
      }

      final data = jsonDecode(resp.body);
      final candidates = data['candidates'] as List<dynamic>?;
      if (candidates == null || candidates.isEmpty) {
        return "Tidak ada feedback AI yang diterima.";
      }
      final parts =
          candidates.first['content']?['parts'] as List<dynamic>? ?? const [];
      if (parts.isEmpty) return "Tidak ada feedback AI yang diterima.";
      final text = parts.first['text']?.toString().trim() ?? "";
      return text.isNotEmpty ? text : "Tidak ada feedback AI yang diterima.";
    } catch (e) {
      return "Gagal mengambil feedback AI: $e";
    }
  }
}
