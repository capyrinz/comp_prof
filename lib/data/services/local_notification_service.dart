import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:network_layer/network_layer.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../domain/services/game_notification_service.dart';
import '../config/app_config.dart';

/// Реализация локальных уведомлений о начале игры.
///
/// Назначение: один раз проинициализировать плагин и часовой пояс, проверить
/// разрешения Android 13+ и спланировать напоминание за час до игры.
///
/// Дата создания: 24-11-2026
/// Автор создания: 7
class LocalGameNotificationService implements GameNotificationService {
  LocalGameNotificationService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String _channelId = 'game_channel_id';
  static const String _channelName = 'Game Notifications';
  static const String _channelDescription = 'Уведомления о начале игр';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  @override
  Future<void> initialize() async {
    try {
      tz.initializeTimeZones();
      tz.setLocalLocation(_resolveLocation());

      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/launcher_icon');
      await _plugin.initialize(
        const InitializationSettings(android: androidSettings),
      );

      final AndroidFlutterLocalNotificationsPlugin? android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final bool? notificationsEnabled = await android
          ?.areNotificationsEnabled();
      if (notificationsEnabled == false) {
        final bool? granted = await android?.requestNotificationsPermission();
        AppLogger.debug(
          'NotificationService',
          'Разрешения',
          'Пользователь ответил на запрос уведомлений: $granted',
        );
      }
      AppLogger.debug(
        'NotificationService',
        'Разрешения',
        'Уведомления разрешены: $notificationsEnabled',
      );
      _initialized = true;
      AppLogger.info(
        'NotificationService',
        'Инициализация',
        'Плагин уведомлений готов',
      );
    } catch (error, stackTrace) {
      // Инициализация не должна блокировать запуск приложения.
      _initialized = false;
      AppLogger.error(
        'NotificationService',
        'Инициализация',
        '$error — $stackTrace',
      );
    }
  }

  @override
  Future<void> scheduleGameNotification({
    required int id,
    required String gameName,
    required DateTime gameDateTime,
  }) async {
    if (!_initialized) return;

    final DateTime scheduledTime = gameDateTime.subtract(
      const Duration(hours: 1),
    );
    if (!scheduledTime.isAfter(DateTime.now())) return;

    try {
      await _plugin.zonedSchedule(
        id,
        'Скоро игра!',
        'Ваша игра "$gameName" начнётся через 1 час. Приготовьтесь к бою!',
        tz.TZDateTime.from(scheduledTime, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: _channelDescription,
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
      AppLogger.debug(
        'NotificationService',
        'Уведомление',
        'Запланировано на $scheduledTime',
      );
    } catch (error, stackTrace) {
      AppLogger.error(
        'NotificationService',
        'Уведомление',
        '$error — $stackTrace',
      );
    }
  }

  /// Возвращает настроенный IANA-пояс, при ошибке — UTC.
  tz.Location _resolveLocation() {
    try {
      return tz.getLocation(AppConfig.notificationTimezone);
    } catch (_) {
      return tz.UTC;
    }
  }
}
