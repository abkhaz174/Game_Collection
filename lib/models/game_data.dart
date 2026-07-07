// models/game_data.dart
// ============================================================
// Файл: game_data.dart
// Назначение: Управление сохранением и загрузкой рекордов.
// Использует паттерн "Синглтон" — один экземпляр на всё приложение.
// ============================================================

import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class GameData {
  // ---- СИНГЛТОН ----
  static final GameData _instance = GameData._internal();
  factory GameData() => _instance;   // фабрика возвращает один экземпляр
  GameData._internal();              // приватный конструктор

  // Ключ для хранения в SharedPreferences
  static const String _storageKey = 'game_data';

  // Рекорды
  int memoryBestScore = 0;
  int targetBestScore = 0;
  int guessBestScore = 0;

  // ---- ЗАГРУЗКА ----
  Future<void> loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? jsonString = prefs.getString(_storageKey);
      if (jsonString == null) return;
      final Map<String, dynamic> data = jsonDecode(jsonString);
      memoryBestScore = data['memory_best'] ?? 0;
      targetBestScore = data['target_best'] ?? 0;
      guessBestScore = data['guess_best'] ?? 0;
    } catch (e) {
      print('Ошибка загрузки данных: $e');
    }
  }

  // ---- СОХРАНЕНИЕ ----
  Future<void> saveData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final Map<String, dynamic> data = {
        'memory_best': memoryBestScore,
        'target_best': targetBestScore,
        'guess_best': guessBestScore,
      };
      await prefs.setString(_storageKey, jsonEncode(data));
    } catch (e) {
      print('Ошибка сохранения данных: $e');
    }
  }

  // ---- ОБНОВЛЕНИЕ РЕКОРДОВ ----
  Future<void> updateMemoryScore(int score) async {
    if (score > memoryBestScore) {
      memoryBestScore = score;
      await saveData();
    }
  }
  Future<void> updateTargetScore(int score) async {
    if (score > targetBestScore) {
      targetBestScore = score;
      await saveData();
    }
  }
  Future<void> updateGuessScore(int score) async {
    if (score > guessBestScore) {
      guessBestScore = score;
      await saveData();
    }
  }

  // ---- СБРОС (для тестов) ----
  Future<void> resetAllScores() async {
    memoryBestScore = 0;
    targetBestScore = 0;
    guessBestScore = 0;
    await saveData();
  }
}