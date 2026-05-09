# Modul Fitur VoiceMate (Versi Mahasiswa)

## Ringkasnya
VoiceMate itu aplikasi latihan pelafalan bahasa Inggris yang kerasa kayak coach pribadi. Alurnya: login, pilih mode (Practice/Training Path/Daily Challenge), rekam, dapet nilai + saran, lalu progres dan badge dicatat.

## Akses & Akun
- Login/Sign Up pakai email + password (Firebase Auth) di `lib/auth_gate.dart` & `lib/screens/login_screen.dart`.
- Bisa pindah mode Sign In / Sign Up di layar yang sama.

## Navigasi Utama
- Bottom nav 3 tab di `lib/screens/main_navigation.dart`:
  - Practice (latihan cepat)
  - Training Path (kurikulum berjenjang)
  - Progress (leveling dan statistik)

## Mode Latihan (Practice)
File: `lib/screens/practice_screen.dart` plus service terkait.
- Input kalimat target (default atau kiriman dari Path/Daily).
- Tombol mic start/stop, hasil ucapan ditampilkan.
- Skoring dasar (`ScoringService`): exact match = 100, selain itu 60 (dummy, bisa diganti engine lain).
- Feedback singkat (`FeedbackService`): kalimat motivasi berdasar skor.
- AI Coach lokal (`AiCoachService`): deteksi kata yang hilang/miss dan kasih saran per kata.
- Phoneme Coach (`phoneme_coach_service.dart`): tips bunyi khusus ("th", "r vs l", "-tion", vokal panjang).
- Analisis kata dan heatmap (`word_analysis_service.dart`, `heatmap_service.dart`): skor per kata dan indikasi kata kurang pas.
- TTS dummy (`tts_service.dart`): placeholder supaya UI tidak crash saat speak/stop.
- Streak (`streak_service.dart`): update hari latihan beruntun.

## Training Path (Kurikulum)
File: `lib/screens/training_path_screen.dart`, `lib/services/training_path_service.dart`.
- List materi berlevel: Basic Greeting -> Daily Conversation -> Pronunciation Focus -> Advanced Sentence.
- Tiap item punya minimal level; tap langsung buka Practice dengan kalimat itu.

## Daily Challenge
File: `lib/screens/daily_challenge_screen.dart`, `lib/services/daily_challenge_service.dart`.
- Satu kalimat tantangan harian, berubah sesuai tanggal.
- Tombol Continue kirim ke Practice dengan kalimat hari ini.

## Progress dan Leveling
File: `lib/screens/progress_screen.dart`, `progress_service.dart`, `level_service.dart`.
- Hitung total latihan dan rata-rata skor.
- Level name (Beginner -> Fluent) plus progress bar animasi ke level berikutnya.
- Ada tombol logout di app bar.

## Badge dan Gamifikasi
File: `badge_service.dart`, `models/achievement_badge.dart`, dialog widget terkait.
- Badge contoh: First Practice, Five Practice, High Score.
- Cek kelayakan berdasar total latihan dan average score; simpan yang sudah terbuka.

## Leaderboard
File: `lib/screens/leaderboard_screen.dart`, `leaderboard_service.dart`.
- Weekly leaderboard dummy: urutan rank dan skor.

## Bahasa dan Lokalisasi
File: `lib/screens/language_screen.dart`, `lib/l10n/*`.
- Pilih English atau Bahasa Indonesia; teks diambil dari file lokalisasi.

## Layanan AI Eksternal (Opsional)
File: `lib/services/ai_feedback_service.dart`.
- Contoh call OpenAI (perlu API key di `_apiKey`).
- Balikin satu kalimat coaching fokus stress/clarity/fluency.

## Model Data Utama
- `PracticeResult`: target, spoken, score, feedback.
- `PhonemeFeedback`, `AiCoachFeedback`, `LeaderboardEntry`, `AchievementBadge`, dan lain-lain.

## Alur Cepat Pengguna
1. Login atau daftar.
2. Pilih mode: Practice cepat, Training Path, atau Daily Challenge.
3. Rekam, dapat skor, feedback, dan tips fonem.
4. Streak, level, dan badge ikut ter-update.
5. Cek progres dan leaderboard.
