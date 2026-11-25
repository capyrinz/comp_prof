/// Абстракция планировщика локальных уведомлений.
///
/// Назначение: описать инициализацию и создание напоминания об игре.
///
/// Дата создания: 24-11-2026
/// Автор создания: 7
abstract class GameNotificationService {
  Future<void> initialize();

  Future<void> scheduleGameNotification({
    required int id,
    required String gameName,
    required DateTime gameDateTime,
  });
}
