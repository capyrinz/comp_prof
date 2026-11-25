import 'dart:async';

import 'package:flutter/material.dart';
import 'package:network_layer/network_layer.dart';
import 'package:ui_kit/ui_kit.dart';

import '../di/dependency_scope.dart';
import '../navigation/app_routes.dart';
import 'registration_screen.dart';

/// Онбординг из трёх экранов, показываемый только при первом запуске.
///
/// Дата создания: 15-11-2026
/// Автор создания: 7
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, dynamic>> _onboardingData =
      const <Map<String, dynamic>>[
        <String, dynamic>{
          'title': 'Get Paid! Playing\nVideo Game',
          'description': 'Earn points and real cash when you win a battle with no delay in cashing out',
          'icon': Icons.monetization_on,
        },
        <String, dynamic>{
          'title': 'Schedule Games\nWith Friends',
          'description': 'Easily create an upcoming event and get ready for battle. Yeah! real combat fella.',
          'icon': Icons.calendar_month,
        },
        <String, dynamic>{
          'title': 'Text, Audio and\nVideo Chat',
          'description': 'Intuitive real life experience on mobile. Chat with fellow gamers before and after combat for free!',
          'icon': Icons.chat_bubble,
        },
      ];

  @override
  void initState() {
    super.initState();
    AppLogger.info('OnboardingScreen', 'Жизненный цикл', 'initState');
  }

  @override
  void dispose() {
    _pageController.dispose();
    AppLogger.info('OnboardingScreen', 'Жизненный цикл', 'dispose');
    super.dispose();
  }

  Future<void> _goToRegistration() async {
    final AppDependencies dependencies = DependencyScope.of(context);
    await dependencies.sessionRepository.completeOnboarding();
    unawaited(
      dependencies.analytics.reportEvent('onboarding_finish', <String, Object>{
        'pages': _onboardingData.length,
      }),
    );
    if (!mounted) return;
    AppLogger.info('OnboardingScreen', 'Навигация', 'Переход к регистрации');
    await Navigator.of(context).pushReplacement(
      AppRoutes.route(AppRoutes.registration, const RegistrationScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: _goToRegistration,
                child: Text(
                  'Skip',
                  style: AppTextStyles.captionSemibold.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (int index) =>
                    setState(() => _currentPage = index),
                itemCount: _onboardingData.length,
                itemBuilder: (BuildContext context, int index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _onboardingData[index]['icon'] as IconData,
                          size: 200,
                          color: AppColors.primary.withValues(alpha: 0.2),
                        ),
                        const SizedBox(height: 40),
                        Text(
                          _onboardingData[index]['title']! as String,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.title2Semibold.copyWith(
                            color: AppColors.primary,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          _onboardingData[index]['description']! as String,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.textRegular.copyWith(
                            color: AppColors.black,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  AppPagination(
                    currentIndex: _currentPage,
                    count: _onboardingData.length,
                  ),
                  const SizedBox(height: 32),
                  if (_currentPage == 2)
                    AppButton(
                      text: "Let's Combat!",
                      onPressed: _goToRegistration,
                    )
                  else
                    const SizedBox(height: 56),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
