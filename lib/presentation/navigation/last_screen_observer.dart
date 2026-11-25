import 'package:flutter/widgets.dart';

import '../../domain/repositories/session_repository.dart';
import 'app_routes.dart';

/// Наблюдатель навигации, сохраняющий последний открытый экран.
///
/// Исключает служебные экраны заставки и аутентификации, чтобы после
/// перезапуска пользователь возвращался в основную часть приложения.
///
/// Дата создания: 24-11-2026
/// Автор создания: 7
class LastScreenObserver extends NavigatorObserver {
  LastScreenObserver(this._repository);

  static const Set<String> _ignoredRoutes = <String>{
    AppRoutes.splash,
    AppRoutes.onboarding,
    AppRoutes.registration,
    AppRoutes.login,
  };

  final SessionRepository _repository;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _remember(route);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _remember(previousRoute);
  }

  void _remember(Route<dynamic>? route) {
    final String? name = route?.settings.name;
    if (name == null || _ignoredRoutes.contains(name)) return;
    _repository.saveLastScreen(name);
  }
}
