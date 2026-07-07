// screens/target_game.dart
// ============================================================
// Файл: target_game.dart
// Игра "Цели" (Tap Target).
// Нажимай на появляющиеся мишени, пока не промахнешься.
// ============================================================

import 'package:flutter/material.dart';
import 'package:game_collection/utils/constants.dart';
import 'package:game_collection/models/game_data.dart';
import 'dart:math';
import 'dart:async';

class TargetGameScreen extends StatefulWidget {
  const TargetGameScreen({super.key});

  @override
  State<TargetGameScreen> createState() => _TargetGameScreenState();
}

class _TargetGameScreenState extends State<TargetGameScreen> {
  // ---- ИГРОВЫЕ ПЕРЕМЕННЫЕ ----

  bool isPlaying = false; // идет ли игра
  int score = 0; // текущий счет (попадания)
  int bestScore = 0; // рекорд

  // Позиция мишени (относительные координаты от 0 до 1)
  double targetX = 0.5;
  double targetY = 0.5;
  bool targetVisible = false; // видна ли мишень сейчас

  Timer? _timer; // таймер для исчезновения мишени
  double _speed = 1.0; // скорость игры (сложность)

  final GameData gameData = GameData();

  // ---- ЗАГРУЗКА ДАННЫХ ----

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await gameData.loadData();
    setState(() {
      bestScore = gameData.targetBestScore;
    });
  }

  // ---- ЛОГИКА ИГРЫ ----

  // Начать игру
  void startGame() {
    setState(() {
      isPlaying = true;
      score = 0;
      _speed = 1.0; // начальная скорость
      targetVisible = false;
    });
    _spawnTarget(); // создаём первую мишень
  }

  // Создать новую мишень в случайном месте
  void _spawnTarget() {
    if (!isPlaying) return; // если игра не активна — выходим

    // Генерируем случайные координаты (с отступами от краев)
    setState(() {
      targetX = 0.05 + Random().nextDouble() * 0.9; // от 5% до 95% ширины
      targetY = 0.05 + Random().nextDouble() * 0.8; // от 5% до 85% высоты (учитываем AppBar)
      targetVisible = true;
    });

    // Отменяем старый таймер, если он был
    _timer?.cancel();

    // Запускаем новый таймер: мишень исчезнет через (1000 / скорость) миллисекунд
    _timer = Timer(Duration(milliseconds: (1000 / _speed).round()), () {
      // Если мишень всё ещё видна (т.е. в неё не попали) — это промах
      if (targetVisible) {
        _gameOver();
      }
    });
  }

  // Обработка попадания по мишени
  void onTargetTap() {
    if (!targetVisible) return; // если мишень не видна — игнорируем

    // Попадание!
    setState(() {
      targetVisible = false; // убираем мишень
      score++; // увеличиваем счёт
      _speed += 0.2; // увеличиваем скорость (усложняем игру)
    });

    // Отменяем старый таймер (чтобы не сработал промах)
    _timer?.cancel();
    // Сразу создаём новую мишень
    _spawnTarget();
  }

  // Окончание игры (промах)
  void _gameOver() async {
    setState(() {
      isPlaying = false;
      targetVisible = false;
    });
    _timer?.cancel(); // останавливаем таймер

    // Обновляем рекорд
    if (score > bestScore) {
      await gameData.updateTargetScore(score);
      setState(() {
        bestScore = score;
      });
    }

    // Показываем диалог
    _showGameOverDialog();
  }

  // Диалог окончания игры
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
              startGame(); // перезапускаем
            },
            child: const Text('Играть снова', style: TextStyle(color: AppConstants.accentColor)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context); // выходим в меню
            },
            child: const Text('Выйти', style: TextStyle(color: Colors.grey)),
          ),
        ],
      ),
    );
  }

  // ---- ПОСТРОЕНИЕ ИНТЕРФЕЙСА ----

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.primaryBackground,
      appBar: AppBar(
        title: const Text('🎯 Цели', style: TextStyle(color: Colors.white)),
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
      body: isPlaying
          ? GestureDetector(
              // Обработчик нажатия на пустое место (ничего не делает, чтобы случайно не завершить игру)
              onTap: () {},
              child: Stack(
                children: [
                  // Фоновый контейнер (заполняет всё пространство)
                  Container(color: AppConstants.primaryBackground),
                  // Если мишень видна — отображаем её
                  if (targetVisible)
                    Positioned(
                      // Рассчитываем координаты в пикселях
                      left: targetX * (MediaQuery.of(context).size.width - 80),
                      top: targetY * (MediaQuery.of(context).size.height - 200),
                      child: GestureDetector(
                        onTap: onTargetTap, // попадание
                        child: TweenAnimationBuilder(
                          // Анимация появления (масштаб от 0 до 1)
                          duration: const Duration(milliseconds: 200),
                          tween: Tween<double>(begin: 0.0, end: 1.0),
                          builder: (_, double scale, __) {
                            return Transform.scale(
                              scale: scale,
                              child: Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  color: AppConstants.targetColor,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppConstants.targetColor.withOpacity(0.5),
                                      blurRadius: 20,
                                      spreadRadius: 10,
                                    ),
                                  ],
                                ),
                                child: const Center(
                                  child: Text('🎯', style: TextStyle(fontSize: 40)),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                ],
              ),
            )
          : Center(
              // Экран ожидания
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Нажимай на мишени!',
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

  // Очистка таймера при закрытии экрана (чтобы не было утечек памяти)
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}