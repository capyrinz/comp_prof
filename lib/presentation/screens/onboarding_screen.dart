import 'dart:async';

import 'package:flutter/material.dart';
import 'package:network_layer/network_layer.dart';
import 'package:ui_kit/ui_kit.dart';

import '../di/dependency_scope.dart';
import '../navigation/app_routes.dart';
import '../widgets/app_image.dart';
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
          'image': 'assets/images/onBoard1.png',
        },
        <String, dynamic>{
          'title': 'Schedule Games\nWith Friends',
          'description': 'Easily create an upcoming event and get ready for battle. Yeah! real combat fella.',
          'image': 'assets/images/onBoard2.png',
        },
        <String, dynamic>{
          'title': 'Join Combats\nAnd Win',
          'description': 'Intuitive real life experience on mobile. Find opponents and join combats for free!',
          'image': 'assets/images/onBoard3.png',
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
                        Flexible(
                          child: AppImage(
                            _onboardingData[index]['image']! as String,
                            fit: BoxFit.contain,
                            cacheWidth: 900,
                          ),
                        ),
                        const SizedBox(height: 32),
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
