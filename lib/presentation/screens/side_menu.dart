import 'dart:async';

import 'package:flutter/material.dart';
import 'package:network_layer/network_layer.dart';
import 'package:ui_kit/ui_kit.dart';

import '../di/dependency_scope.dart';
import '../navigation/app_routes.dart';
import '../widgets/app_avatar.dart';
import '../widgets/app_icon.dart';
import 'discover_combats_screen.dart';
import 'player_information_screen.dart';
import 'schedule_game_screen.dart';
import 'splash_screen.dart';
import 'statistics_screen.dart';

/// Боковое меню с навигацией и выходом из аккаунта.
///
/// Дата создания: 15-11-2026
/// Автор создания: 7
class SideMenu extends StatelessWidget {
  const SideMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.white,
      child: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                icon: const Icon(Icons.close, color: AppColors.primary),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                children: [
                  const AppAvatar(radius: 24),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Stone Stellar', style: AppTextStyles.textMedium),
                      Row(
                        children: [
                          const AppIcon(
                            'assets/icons/royal-crown gold.png',
                            size: 14,
                            fallback: Icons.star,
                            fallbackColor: AppColors.success,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Gold Player',
                            style: AppTextStyles.caption2Regular,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Divider(color: AppColors.cardStroke),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildMenuItem(
                    context,
                    iconAsset: 'assets/icons/Profile Icon pink.png',
                    title: 'My Profile',
                    routeName: AppRoutes.playerInformation,
                    screenBuilder: () =>
                        const PlayerInformationScreen(isCurrentUser: true),
                  ),
                  _buildMenuItem(
                    context,
                    iconAsset: 'assets/icons/Schedule Icon pink.png',
                    title: 'Schedule',
                    routeName: AppRoutes.scheduleGame,
                    screenBuilder: () => const ScheduleGameScreen(),
                  ),
                  _buildMenuItem(
                    context,
                    iconAsset: 'assets/icons/Statistics Icon pink.png',
                    title: 'Statistics',
                    routeName: AppRoutes.statistics,
                    screenBuilder: () => const StatisticsScreen(),
                  ),
                  _buildMenuItem(
                    context,
                    iconAsset: 'assets/icons/Location_Pin pink.png',
                    title: 'Discover Combat',
                    routeName: AppRoutes.discoverCombats,
                    screenBuilder: () => const DiscoverCombatsScreen(),
                  ),
                  _buildMenuItem(
                    context,
                    iconAsset: 'assets/icons/Change Language Icon pink.png',
                    title: 'Change Language',
                  ),
                  _buildMenuItem(
                    context,
                    iconAsset: 'assets/icons/Change Skin pink.png',
                    title: 'Change App Skin',
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const AppIcon(
                'assets/icons/Logout Icon pink.png',
                size: 22,
                fallback: Icons.logout,
                fallbackColor: AppColors.error,
              ),
              title: Text(
                'Logout',
                style: AppTextStyles.textRegular.copyWith(
                  color: AppColors.error,
                ),
              ),
              onTap: () => _logout(context),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    AppLogger.info(
      'SideMenu',
      'Пользовательский ввод',
      'Нажата кнопка "Logout"',
    );
    final AppDependencies dependencies = DependencyScope.of(context);
    await dependencies.authRepository.logout();
    await dependencies.sessionRepository.clearSession();
    unawaited(dependencies.analytics.reportEvent('logout'));
    if (!context.mounted) return;
    await Navigator.of(context).pushAndRemoveUntil(
      AppRoutes.route(AppRoutes.splash, const SplashScreen()),
      (Route<dynamic> route) => false,
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required String iconAsset,
    required String title,
    String? routeName,
    Widget Function()? screenBuilder,
  }) {
    return ListTile(
      leading: AppIcon(
        iconAsset,
        size: 22,
        fallback: Icons.circle_outlined,
        fallbackColor: AppColors.primary,
      ),
      title: Text(title, style: AppTextStyles.textRegular),
      onTap: () {
        Navigator.pop(context);
        if (screenBuilder == null || routeName == null) {
          AppLogger.debug(
            'SideMenu',
            'Навигация',
            'Раздел "$title" в разработке',
          );
          return;
        }
        AppLogger.debug('SideMenu', 'Навигация', 'Переход на $routeName');
        Navigator.push(context, AppRoutes.route(routeName, screenBuilder()));
      },
    );
  }
}
