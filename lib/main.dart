import 'package:flutter/material.dart';
import 'package:network_layer/network_layer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ui_kit/ui_kit.dart';

import 'data/config/app_config.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/session_repository_impl.dart';
import 'data/services/appmetrica_analytics_service.dart';
import 'data/services/local_notification_service.dart';
import 'data/services/noop_analytics_service.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/repositories/session_repository.dart';
import 'domain/services/analytics_service.dart';
import 'domain/services/game_notification_service.dart';
import 'presentation/di/dependency_scope.dart';
import 'presentation/navigation/last_screen_observer.dart';
import 'presentation/screens/splash_screen.dart';

/// Точка входа приложения.
///
/// Назначение: инициализировать движок, локальные сервисы и собрать граф
/// зависимостей по принципу Dependency Inversion до запуска UI.
///
/// Дата создания: 24-11-2026
/// Автор создания: 7
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final SessionRepository session = SharedPreferencesSessionRepository(prefs);
  final GameNotificationService notifications = LocalGameNotificationService();
  final AnalyticsService analytics = AppConfig.appmetricaApiKey.isEmpty
      ? NoopAnalyticsService()
      : AppMetricaAnalyticsService();
  final AuthRepository auth = ApiAuthRepository(
    ApiClient(baseUrl: AppConfig.apiBaseUrl),
  );

  await notifications.initialize();
  await analytics.activate();

  AppLogger.info('main', 'Запуск', 'Приложение инициализировано');
  runApp(
    MyApp(
      dependencies: AppDependencies(
        sessionRepository: session,
        authRepository: auth,
        notifications: notifications,
        analytics: analytics,
      ),
    ),
  );
}

/// Корневой виджет с маршрутизацией и единым контейнером зависимостей.
///
/// Дата создания: 24-11-2026
/// Автор создания: 7
class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return DependencyScope(
      dependencies: dependencies,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'GAMETIME',
        theme: AppTheme.light,
        navigatorObservers: <NavigatorObserver>[
          LastScreenObserver(dependencies.sessionRepository),
        ],
        home: const SplashScreen(),
      ),
    );
  }
}
