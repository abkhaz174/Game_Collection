// screens/memory_game.dart
// ============================================================
// Файл: memory_game.dart
// Игра "Цветовая память" с улучшенной анимацией подсветки.
// ============================================================

import 'package:flutter/material.dart';
import 'package:game_collection/utils/constants.dart';
import 'package:game_collection/models/game_data.dart';
import 'dart:async';

class MemoryGameScreen extends StatefulWidget {
  const MemoryGameScreen({super.key});

  @override
  State<MemoryGameScreen> createState() => _MemoryGameScreenState();
}

class _MemoryGameScreenState extends State<MemoryGameScreen> {
  final List<Color> colors = AppConstants.memoryGameColors;
  final List<String> colorNames = ['Красный', 'Зеленый', 'Синий', 'Желтый'];

  List<int> sequence = [];
  List<int> playerSequence = [];
  int currentStep = 0;
  int score = 0;
  bool isPlaying = false;
  bool isShowing = false;

  // Индекс текущего подсвечиваемого цвета
  int? highlightedIndex;

  final GameData gameData = GameData();
  int bestScore = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await gameData.loadData();
    setState(() {
      bestScore = gameData.memoryBestScore;
    });
  }

  void startGame() {
    setState(() {
      sequence.clear();
      playerSequence.clear();
      currentStep = 0;
      score = 0;
      isPlaying = true;
      isShowing = false;
      highlightedIndex = null;
    });
    _nextRound();
  }

  void _nextRound() {
    final int newColor = (DateTime.now().millisecondsSinceEpoch % 4).toInt();
    setState(() {
      sequence.add(newColor);
      currentStep = 0;
      playerSequence.clear();
    });
    _showSequence();
  }

  // ---- ПОКАЗ ПОСЛЕДОВАТЕЛЬНОСТИ С ПОДСВЕТКОЙ ----
  void _showSequence() async {
    setState(() {
      isShowing = true;
      highlightedIndex = null;
    });

    // Проходим по всем элементам последовательности
    for (int i = 0; i < sequence.length; i++) {
      // Подсвечиваем текущий цвет
      setState(() {
        highlightedIndex = sequence[i];
      });

      // Ждём 2 секунды (время свечения)
      await Future.delayed(const Duration(seconds: 2));

      // Гасим подсветку
      setState(() {
        highlightedIndex = null;
      });

      // Небольшая пауза между цветами
      await Future.delayed(const Duration(milliseconds: 300));
    }

    // После показа даём игроку вводить
    setState(() {
      isShowing = false;
      highlightedIndex = null;
    });
  }

  void onColorTap(int index) {
    if (!isPlaying || isShowing) return;

    setState(() {
      playerSequence.add(index);
    });

    if (playerSequence.last != sequence[currentStep]) {
      _gameOver();
      return;
    }

    setState(() {
      currentStep++;
      if (currentStep == sequence.length) {
        score++;
        _nextRound();
      }
    });
  }

  void _gameOver() async {
    setState(() {
      isPlaying = false;
    });
    if (score > bestScore) {
      await gameData.updateMemoryScore(score);
      setState(() {
        bestScore = score;
      });
    }
    _showGameOverDialog();
  }

  void _showGameOverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppConstants.primaryBackground,
        title: const Text('Игра окончена!', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Счет: $score', style: TextStyle(color: AppConstants.textColor, fontSize: 24)),
            const SizedBox(height: 8),
            Text('Рекорд: $bestScore', style: TextStyle(color: AppConstants.secondaryTextColor)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              startGame();
            },
            child: const Text('Играть снова', style: TextStyle(color: AppConstants.accentColor)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context); // возврат в меню
            },
            child: const Text('Выйти', style: TextStyle(color: Colors.grey)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.primaryBackground,
      appBar: AppBar(
        title: const Text('🧠 Цветовая память', style: TextStyle(color: Colors.white)),
        backgroundColor: AppConstants.primaryBackground,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Счет: $score', style: const TextStyle(color: Colors.white, fontSize: 14)),
                Text('Рекорд: $bestScore', style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
      body: Center(
        child: isPlaying
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    isShowing ? 'Запоминай...' : 'Повторяй!',
                    style: const TextStyle(color: Colors.white, fontSize: 24),
                  ),
                  const SizedBox(height: 20),
                  GridView.count(
                    shrinkWrap: true,
                    crossAxisCount: 2,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                    padding: const EdgeInsets.all(20),
                    children: List.generate(4, (index) {
                      // Определяем, подсвечен ли этот цвет
                      final bool isHighlighted = (highlightedIndex == index);
                      return GestureDetector(
                        onTap: isShowing ? null : () => onColorTap(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          decoration: BoxDecoration(
                            color: isHighlighted
                                ? colors[index].withOpacity(1.0) // полная яркость
                                : colors[index].withOpacity(0.5), // приглушённый
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: isHighlighted
                                ? [
                                    BoxShadow(
                                      color: colors[index].withOpacity(0.8),
                                      blurRadius: 30,
                                      spreadRadius: 10,
                                    ),
                                  ]
                                : [],
                            border: isHighlighted
                                ? Border.all(color: Colors.white, width: 3)
                                : null,
                          ),
                          child: Center(
                            child: Text(
                              colorNames[index],
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Готов начать?',
                    style: TextStyle(color: Colors.white, fontSize: 28),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: startGame,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstants.accentColor,
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                    ),
                    child: const Text('Начать игру', style: TextStyle(color: Colors.white, fontSize: 18)),
                  ),
                  const SizedBox(height: 10),
                  Text('Рекорд: $bestScore', style: TextStyle(color: AppConstants.secondaryTextColor)),
                ],
              ),
      ),
    );
  }
}