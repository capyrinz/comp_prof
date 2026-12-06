/// Абстракция сервиса аналитики.
///
/// Назначение: отправлять пользовательские события без внешнего сервиса.
///
/// Дата создания: 24-11-2026
/// Автор создания: 7
abstract class AnalyticsService {
  Future<void> activate();

  Future<void> reportEvent(String eventName, [Map<String, Object>? attributes]);
}
