/// Абстракция сервиса аналитики.
///
/// Назначение: отправлять пользовательские события без привязки к AppMetrica.
///
/// Дата создания: 24-11-2026
/// Автор создания: 7
abstract class AnalyticsService {
  Future<void> activate();

  Future<void> reportEvent(String eventName, [Map<String, Object>? attributes]);
}
