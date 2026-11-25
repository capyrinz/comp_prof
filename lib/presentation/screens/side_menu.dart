import 'dart:async';

import 'package:flutter/material.dart';
import 'package:network_layer/network_layer.dart';
import 'package:ui_kit/ui_kit.dart';

import '../di/dependency_scope.dart';
import '../navigation/app_routes.dart';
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
                  const CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.inputLine,
                    child: Icon(Icons.person, color: AppColors.white),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Stone Stellar', style: AppTextStyles.textMedium),
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            size: 12,
                            color: AppColors.success,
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
            const Divider(color: AppColors.cardLine),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildMenuItem(
                    context,
                    Icons.person_outline,
                    'My Profile',
                    AppRoutes.playerInformation,
                    () => const PlayerInformationScreen(isCurrentUser: true),
                  ),
                  _buildMenuItem(
                    context,
                    Icons.calendar_today_outlined,
                    'Schedule',
                    AppRoutes.scheduleGame,
                    () => const ScheduleGameScreen(),
                  ),
                  _buildMenuItem(
                    context,
                    Icons.bar_chart,
                    'Statistics',
                    AppRoutes.statistics,
                    () => const StatisticsScreen(),
                  ),
                  _buildMenuItem(
                    context,
                    Icons.location_on_outlined,
                    'Discover Combat',
                    AppRoutes.discoverCombats,
                    () => const DiscoverCombatsScreen(),
                  ),
                  _buildMenuItem(
                    context,
                    Icons.chat_bubble_outline,
                    'Chat',
                    null,
                    null,
                  ),
                  _buildMenuItem(
                    context,
                    Icons.language,
                    'Change Language',
                    null,
                    null,
                  ),
                  _buildMenuItem(
                    context,
                    Icons.color_lens_outlined,
                    'Change App Skin',
                    null,
                    null,
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: AppColors.error),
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
    BuildContext context,
    IconData icon,
    String title,
    String? routeName,
    Widget Function()? screenBuilder,
  ) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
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
