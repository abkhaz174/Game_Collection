// screens/main_menu.dart
// ============================================================
// Файл: main_menu.dart
// Назначение: Главный экран приложения с выбором игры.
// Отображает три карточки-кнопки для каждой игры.
// ============================================================

import 'package:flutter/material.dart';
import 'package:game_collection/utils/constants.dart';
import 'package:game_collection/models/game_data.dart';

// Импорты экранов игр (теперь раскомментированы, так как файлы созданы)
import 'package:game_collection/screens/memory_game.dart';
import 'package:game_collection/screens/target_game.dart';
import 'package:game_collection/screens/guess_game.dart';

/// Главный экран приложения.
/// Отображает три карточки игр с иконками, названиями и рекордами.
class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {
  /// Объект для работы с данными (рекорды)
  final GameData gameData = GameData();  // теперь это синглтон
  

  // ============================================================
  /// ИНИЦИАЛИЗАЦИЯ: загружаем рекорды при запуске
  // ============================================================
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  /// Асинхронная загрузка данных
  Future<void> _loadData() async {
    await gameData.loadData();
    setState(() {}); // Обновляем UI после загрузки
  }

  // ============================================================
  /// ПОСТРОЕНИЕ ИНТЕРФЕЙСА
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Фоновый цвет экрана (тёмно-серый)
      backgroundColor: AppConstants.primaryBackground,

      // Верхняя панель с заголовком
      appBar: AppBar(
        title: const Text(
          '🎮 Сборник игр',
          style: TextStyle(
            color: AppConstants.textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppConstants.primaryBackground,
        elevation: 0, // убираем тень
        centerTitle: true, // заголовок по центру
      ),

      // Основное содержимое экрана
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // ============================================================
            /// ВЕРХНИЙ ТЕКСТ-ПРИВЕТСТВИЕ
            // ============================================================
            const Text(
              'Выбери игру и проверь свои навыки! 🚀',
              style: TextStyle(
                color: AppConstants.secondaryTextColor,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 20), // отступ

            // ============================================================
            /// СЕТКА С КАРТОЧКАМИ ИГР
            // ============================================================
            Expanded(
              child: GridView.count(
                crossAxisCount: 2, // две колонки
                crossAxisSpacing: 16, // расстояние между колонками
                mainAxisSpacing: 16, // расстояние между строками
                childAspectRatio: 0.85, // делаем карточки чуть шире (чтобы текст помещался)
                children: [
                  // ----------------------------------------------------------
                  // КАРТОЧКА 1: Игра "Цветовая память"
                  // ----------------------------------------------------------
                  _GameCard(
                    icon: '🧠',
                    title: 'Цветовая\nпамять', // перенос строки
                    description: 'Запомни цвета', // короткое описание
                    bestScore: gameData.memoryBestScore,
                    color: Colors.blue,
                    onTap: () {
                      // Переход к экрану игры "Цветовая память"
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MemoryGameScreen(),
                        ),
                      );
                    },
                  ),

                  // ----------------------------------------------------------
                  // КАРТОЧКА 2: Игра "Цели"
                  // ----------------------------------------------------------
                  _GameCard(
                    icon: '🎯',
                    title: 'Цели',
                    description: 'Нажимай мишени', // коротко
                    bestScore: gameData.targetBestScore,
                    color: Colors.green,
                    onTap: () {
                      // Переход к экрану игры "Цели"
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const TargetGameScreen(),
                        ),
                      );
                    },
                  ),

                  // ----------------------------------------------------------
                  // КАРТОЧКА 3: Игра "Угадай число"
                  // ----------------------------------------------------------
                  _GameCard(
                    icon: '🔢',
                    title: 'Угадай\nчисло',
                    description: 'От 1 до 100', // коротко
                    bestScore: gameData.guessBestScore,
                    color: Colors.orange,
                    onTap: () {
                      // Переход к экрану игры "Угадай число"
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const GuessGameScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
/// ВИДЖЕТ КАРТОЧКИ ИГРЫ
/// 
/// Отображает одну игру в виде карточки с иконкой, названием,
/// описанием и лучшим результатом.
// ============================================================
class _GameCard extends StatelessWidget {
  /// Иконка игры (эмодзи, например 🧠)
  final String icon;

  /// Название игры (например, 'Цветовая память')
  final String title;

  /// Краткое описание (например, 'Запомни цвета')
  final String description;

  /// Лучший результат (рекорд)
  final int bestScore;

  /// Основной цвет карточки (для акцентов, тени и рамки)
  final Color color;

  /// Действие при нажатии (переход в игру)
  final VoidCallback onTap;

  const _GameCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.bestScore,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // GestureDetector обрабатывает нажатия
    return GestureDetector(
      onTap: onTap,
      // TweenAnimationBuilder создаёт анимацию масштаба при нажатии (эффект нажатия)
      child: TweenAnimationBuilder(
        duration: const Duration(milliseconds: 150),
        tween: Tween<double>(begin: 1.0, end: 0.95),
        builder: (context, double scale, child) {
          return Transform.scale(
            scale: scale,
            child: child,
          );
        },
        // Контейнер самой карточки
        child: Container(
          decoration: BoxDecoration(
            color: AppConstants.cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: color.withOpacity(0.5),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.2),
                blurRadius: 15,
                spreadRadius: 5,
              ),
            ],
          ),
          // Отступы внутри карточки
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ----- ИКОНКА (большой эмодзи) -----
                Text(
                  icon,
                  style: const TextStyle(fontSize: 40), // уменьшили с 48 до 40
                ),
                const SizedBox(height: 4), // отступ

                // ----- НАЗВАНИЕ ИГРЫ -----
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppConstants.textColor,
                    fontSize: 16, // уменьшили с 18 до 16
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2), // уменьшили отступ

                // ----- ОПИСАНИЕ (короткое) -----
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppConstants.secondaryTextColor,
                    fontSize: 11, // уменьшили с 12 до 11
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8), // уменьшили отступ

                // ----- БЛОК РЕКОРДА -----
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '🏆 $bestScore',
                    style: const TextStyle(
                      color: AppConstants.textColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 13, // уменьшили с 14 до 13
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}