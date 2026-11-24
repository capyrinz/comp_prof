/// Централизованная конфигурация приложения.
///
/// Назначение: хранить единственные источники истины для адреса API, ключа
/// AppMetrica и часового пояса уведомлений.
///
/// Дата создания: 24-11-2026
/// Автор создания: 7
class AppConfig {
  const AppConfig._();

  /// Адрес реального REST API; передаётся через --dart-define=API_BASE_URL=...
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  /// Ключ передаётся через --dart-define=APPMETRICA_API_KEY=...
  static const String appmetricaApiKey = String.fromEnvironment(
    'APPMETRICA_API_KEY',
    defaultValue: '',
  );

  /// IANA-часовой пояс для локальных уведомлений.
  static const String notificationTimezone = String.fromEnvironment(
    'NOTIFICATION_TIMEZONE',
    defaultValue: 'Europe/Moscow',
  );
}
