import 'package:appmetrica_plugin/appmetrica_plugin.dart';
import 'package:network_layer/network_layer.dart';

import '../../domain/services/analytics_service.dart';
import '../config/app_config.dart';

/// Реализация аналитики на базе Яндекс AppMetrica.
///
/// Назначение: активировать метрику при старте и отправлять именованные
/// события пользовательской активности, не допуская падения приложения
/// при отсутствии ключа или сетевой недоступности сервиса.
///
/// Дата создания: 24-11-2026
/// Автор создания: 7
class AppMetricaAnalyticsService implements AnalyticsService {
  bool _activated = false;

  @override
  Future<void> activate() async {
    if (AppConfig.appmetricaApiKey.isEmpty) {
      AppLogger.error(
        'AnalyticsService',
        'Инициализация',
        'APPMETRICA_API_KEY не задан, метрика не активирована',
      );
      return;
    }
    try {
      await AppMetrica.activate(AppMetricaConfig(AppConfig.appmetricaApiKey));
      _activated = true;
      AppLogger.info(
        'AnalyticsService',
        'Инициализация',
        'AppMetrica активирована',
      );
    } catch (error, stackTrace) {
      AppLogger.error(
        'AnalyticsService',
        'Инициализация',
        '$error — $stackTrace',
      );
    }
  }

  @override
  Future<void> reportEvent(
    String eventName, [
    Map<String, Object>? attributes,
  ]) async {
    if (!_activated) return;
    try {
      await AppMetrica.reportEventWithMap(eventName, attributes);
      AppLogger.debug(
        'AnalyticsService',
        'Событие',
        '$eventName — $attributes',
      );
    } catch (error, stackTrace) {
      AppLogger.error(
        'AnalyticsService',
        'Событие',
        '$eventName: $error — $stackTrace',
      );
    }
  }
}
