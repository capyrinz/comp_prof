import 'package:flutter/material.dart';

/// Имена маршрутов приложения.
///
/// Назначение: единые идентификаторы экранов для навигации и восстановления
/// последнего экрана после перезапуска.
///
/// Дата создания: 24-11-2026
/// Автор создания: 7
class AppRoutes {
  const AppRoutes._();

  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String registration = '/registration';
  static const String login = '/login';
  static const String landing = '/landing';
  static const String statistics = '/statistics';
  static const String scheduleGame = '/schedule-game';
  static const String discoverCombats = '/discover-combats';
  static const String combatInformation = '/combat-information';
  static const String gameImage = '/game-image';
  static const String gameCircle = '/game-circle';
  static const String gameEnd = '/game-end';
  static const String success = '/success';
  static const String joinSuccess = '/join-success';
  static const String playerInformation = '/player-information';
  static const String chat = '/chat';

  /// Создаёт маршрут с именем, доступным [LastScreenObserver].
  static Route<T> route<T>(String name, Widget page) {
    return MaterialPageRoute<T>(
      builder: (_) => page,
      settings: RouteSettings(name: name),
    );
  }
}
