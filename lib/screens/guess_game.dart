// screens/guess_game.dart
// ============================================================
// Файл: guess_game.dart
// Игра "Угадай число" — угадай число от 1 до 100 за минимум попыток.
// ============================================================

import 'package:flutter/material.dart';
import 'package:game_collection/utils/constants.dart';
import 'package:game_collection/models/game_data.dart';
import 'dart:math';

class GuessGameScreen extends StatefulWidget {
  const GuessGameScreen({super.key});

  @override
  State<GuessGameScreen> createState() => _GuessGameScreenState();
}

class _GuessGameScreenState extends State<GuessGameScreen> {
  int? secretNumber; // загаданное число
  int attempts = 0; // количество попыток
  int bestScore = 0; // лучший результат (минимальное число попыток)
  bool isPlaying = false; // идёт ли игра
  String message = ''; // сообщение для пользователя
  final TextEditingController controller = TextEditingController(); // контроллер для поля ввода
  final GameData gameData = GameData(); // для сохранения рекорда

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Загрузка рекорда
  Future<void> _loadData() async {
    await gameData.loadData();
    setState(() {
      bestScore = gameData.guessBestScore;
    });
  }

  // Начать новую игру
  void startGame() {
    setState(() {
      secretNumber = Random().nextInt(100) + 1; // число от 1 до 100
      attempts = 0;
      isPlaying = true;
      message = 'Введи число от 1 до 100';
      controller.clear();
    });
  }

  // Проверка введённого числа
  void guessNumber() {
    if (!isPlaying) return;
    final text = controller.text;
    if (text.isEmpty) return;
    final guess = int.tryParse(text);
    if (guess == null || guess < 1 || guess > 100) {
      setState(() {
        message = 'Введи число от 1 до 100!';
      });
      return;
    }

    setState(() {
      attempts++;
    });

    if (guess == secretNumber) {
      // Угадал!
      setState(() {
        message = '🎉 Угадал! Это $secretNumber! Попыток: $attempts';
        isPlaying = false;
      });
      // Обновляем рекорд
      if (bestScore == 0 || attempts < bestScore) {
        gameData.updateGuessScore(attempts);
        setState(() {
          bestScore = attempts;
        });
      }
      _showWinDialog();
    } else if (guess < secretNumber!) {
      setState(() {
        message = '❌ Загаданное число БОЛЬШЕ. Попытка $attempts';
      });
    } else {
      setState(() {
        message = '❌ Загаданное число МЕНЬШЕ. Попытка $attempts';
      });
    }
    controller.clear();
  }

  // Диалог победы
  void _showWinDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppConstants.primaryBackground,
        title: const Text('Победа!', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Число: $secretNumber', style: TextStyle(color: AppConstants.textColor)),
            Text('Попыток: $attempts', style: TextStyle(color: AppConstants.textColor)),
            const SizedBox(height: 8),
            Text('Рекорд: $bestScore попыток', style: TextStyle(color: AppConstants.secondaryTextColor)),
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
              Navigator.pop(context);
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
        title: const Text('🔢 Угадай число', style: TextStyle(color: Colors.white)),
        backgroundColor: AppConstants.primaryBackground,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              'Лучшее: $bestScore попыток',
              style: const TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isPlaying)
              Column(
                children: [
                  Text(
                    message,
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: controller,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Введи число...',
                            hintStyle: TextStyle(color: Colors.grey[600]),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.grey[800]!),
                            ),
                            focusedBorder: const OutlineInputBorder(
                              borderSide: BorderSide(color: AppConstants.accentColor),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: guessNumber,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppConstants.accentColor,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                        ),
                        child: const Text('Угадать', style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                ],
              )
            else
              Column(
                children: [
                  const Text(
                    'Угадай число от 1 до 100!',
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
                  Text('Лучший результат: $bestScore попыток',
                      style: TextStyle(color: AppConstants.secondaryTextColor)),
                ],
              ),
          ],
        ),
      ),
    );
  }
}