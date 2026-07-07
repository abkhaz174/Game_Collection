// main.dart
// ============================================================
// Файл: main.dart
// Назначение: Точка входа в приложение.
// Загружает главное меню.
// ============================================================

import 'package:flutter/material.dart';
import 'package:game_collection/screens/main_menu.dart';

void main() {
  runApp(const MyApp());
}

/// Главный виджет приложения.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Сборник игр',
      debugShowCheckedModeBanner: false, // убираем баннер
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF1A1A2E),
      ),
      home: const MainMenuScreen(), // ← теперь открывается главное меню
    );
  }
}