import 'package:flutter/widgets.dart';

import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/session_repository.dart';
import '../../domain/services/analytics_service.dart';
import '../../domain/services/game_notification_service.dart';

/// Набор абстрактных зависимостей приложения.
///
/// Назначение: передать в слой презентации реализации внешних слоёв,
/// не нарушая зависимость только от доменных контрактов.
///
/// Дата создания: 24-11-2026
/// Автор создания: 7
class AppDependencies {
  const AppDependencies({
    required this.sessionRepository,
    required this.authRepository,
    required this.notifications,
    required this.analytics,
  });

  final SessionRepository sessionRepository;
  final AuthRepository authRepository;
  final GameNotificationService notifications;
  final AnalyticsService analytics;
}

/// InheritedWidget, предоставляющий зависимости всему дереву виджетов.
///
/// Дата создания: 24-11-2026
/// Автор создания: 7
class DependencyScope extends InheritedWidget {
  const DependencyScope({
    super.key,
    required this.dependencies,
    required super.child,
  });

  final AppDependencies dependencies;

  static AppDependencies of(BuildContext context) {
    final DependencyScope? scope = context
        .dependOnInheritedWidgetOfExactType<DependencyScope>();
    assert(scope != null, 'DependencyScope не найден в дереве виджетов');
    return scope!.dependencies;
  }

  @override
  bool updateShouldNotify(DependencyScope oldWidget) => false;
}
