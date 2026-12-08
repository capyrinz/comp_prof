import 'dart:async';

import 'package:flutter/material.dart';
import 'package:network_layer/network_layer.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../domain/repositories/session_repository.dart';
import '../di/dependency_scope.dart';
import '../navigation/app_routes.dart';
import '../widgets/app_icon.dart';
import '../widgets/app_image.dart';
import 'main_shell.dart';
import 'onboarding_screen.dart';
import 'registration_screen.dart';
import 'schedule_game_screen.dart';

/// Экран заставки, выбирающий стартовый экран по состоянию сессии.
///
/// Назначение: после первого запуска показывать три экрана онбординга,
/// затем registration/login; при повторном запуске восстанавливать
/// последний экран авторизованного пользователя.
///
/// Дата создания: 15-11-2026
/// Автор создания: 7
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final SessionRepository _session;
  bool _navigationStarted = false;

  @override
  void initState() {
    super.initState();
    AppLogger.info('SplashScreen', 'Жизненный цикл', 'initState');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_navigationStarted) return;
    _navigationStarted = true;
    _session = DependencyScope.of(context).sessionRepository;
    _navigateToNextScreen();
  }

  Future<void> _navigateToNextScreen() async {
    final SessionRepository session = _session;

    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final bool isLoggedIn = await session.isLoggedIn();
    if (!mounted) return;

    final Widget destination;
    final String routeName;

    if (isLoggedIn) {
      final String lastScreen = await session.getLastScreen();
      if (!mounted) return;

      destination = _screenForRoute(lastScreen);
      routeName = _routeNameFor(lastScreen);
      AppLogger.info('SplashScreen', 'Навигация', 'Восстановление: $routeName');
    } else {
      final bool onboardingCompleted = await session.isOnboardingCompleted();
      if (!mounted) return;

      destination = onboardingCompleted
          ? const RegistrationScreen()
          : const OnboardingScreen();
      routeName = onboardingCompleted
          ? AppRoutes.registration
          : AppRoutes.onboarding;
      AppLogger.info('SplashScreen', 'Навигация', 'Старт: $routeName');
    }

    await Navigator.of(context)
        .pushReplacement(AppRoutes.route(routeName, destination));
  }

  Widget _screenForRoute(String route) => switch (route) {
    AppRoutes.statistics || 'statistics' => const MainShell(initialIndex: 0),
    AppRoutes.discoverCombats => const MainShell(initialIndex: 1),
    AppRoutes.scheduleGame => const ScheduleGameScreen(),
    AppRoutes.playerInformation => const MainShell(initialIndex: 4),
    AppRoutes.chat => const MainShell(initialIndex: 3),
    _ => const MainShell(),
  };

  String _routeNameFor(String route) => switch (route) {
    AppRoutes.statistics || 'statistics' => AppRoutes.statistics,
    AppRoutes.discoverCombats => AppRoutes.discoverCombats,
    AppRoutes.scheduleGame => AppRoutes.scheduleGame,
    AppRoutes.playerInformation => AppRoutes.playerInformation,
    AppRoutes.chat => AppRoutes.chat,
    _ => AppRoutes.landing,
  };

  @override
  void dispose() {
    AppLogger.info('SplashScreen', 'Жизненный цикл', 'dispose');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
        child: SafeArea(
          top: false,
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AppIcon(
                      'assets/icons/gametimeSplash.png',
                      size: 100,
                      fallback: Icons.sports_esports,
                      fallbackColor: AppColors.white,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'GAMETIME',
                      style: AppTextStyles.title1ExtraBold.copyWith(
                        color: AppColors.white,
                        letterSpacing: 4,
                      ),
                    ),
                    Text(
                      'CONNECT WITH YOUR REALITY',
                      style: AppTextStyles.caption2Regular.copyWith(
                        color: AppColors.white.withValues(alpha: 0.8),
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SizedBox(
                  width: double.infinity,
                  child: AppImage(
                    'assets/images/Graphics1.png',
                    fit: BoxFit.fitWidth,
                    cacheWidth: 1080,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
