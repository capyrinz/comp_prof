import 'package:network_layer/network_layer.dart';

import '../../domain/services/analytics_service.dart';

/// Реализация аналитики по умолчанию без внешнего сервиса.
///
/// Назначение: сохранить работоспособность приложения без внешнего сервиса
/// и не создавать ложные сетевые события.
///
/// Дата создания: 24-11-2026
/// Автор создания: 7
class NoopAnalyticsService implements AnalyticsService {
  @override
  Future<void> activate() async {
    AppLogger.info('AnalyticsService', 'Инициализация', 'Аналитика отключена');
  }

  @override
  Future<void> reportEvent(
    String eventName, [
    Map<String, Object>? attributes,
  ]) async {
    AppLogger.debug(
      'AnalyticsService',
      'Событие пропущено',
      '$eventName — $attributes',
    );
  }
}
