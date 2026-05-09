// Fungsi: Bottom navigation 4 tab dengan IndexedStack agar state tiap tab tersimpan.
// Koneksi: PracticeScreen, TrainingPathScreen, ListeningGameScreen, ProgressScreen.

import 'package:flutter/material.dart';

import 'listening_game_screen.dart';
import 'practice_screen.dart';
import 'progress_screen.dart';
import 'training_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _index = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();

    _pages = [
      const PracticeScreen(
        customSentence: "Hello, how are you?",
        sequenceMode: true,
        startIndex: 0,
      ),
      const TrainingPathScreen(),
      const ListeningGameScreen(),
      const ProgressScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.mic),
            label: 'Practice',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Path',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.hearing),
            label: 'Listen',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Progress',
          ),
        ],
      ),
    );
  }
}
