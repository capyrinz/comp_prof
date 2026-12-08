import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:network_layer/network_layer.dart';

import '../navigation/app_routes.dart';
import '../widgets/app_avatar.dart';
import '../widgets/app_image.dart';
import 'discover_combats_screen.dart';
import 'schedule_game_screen.dart';
import 'main_shell.dart';
import 'statistics_screen.dart';

/// Класс отвечает за отображение главного экрана приложения с навигацией.
///
/// Дата создания: 15-11-2026
/// Автор создания: 7
class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  @override
  void initState() {
    super.initState();
    AppLogger.info(
      'LandingScreen',
      'Жизненный цикл',
      'Главный экран открыт (initState)',
    );
  }

  @override
  void dispose() {
    AppLogger.info(
      'LandingScreen',
      'Жизненный цикл',
      'Главный экран закрыт (dispose)',
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: AppColors.primary),
          onPressed: () {
            AppLogger.debug(
              'LandingScreen',
              'Пользовательский ввод',
              'Открыто боковое меню',
            );
            MainShell.of(context)?.openDrawer();
          },
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppAvatar(radius: 12),
                const SizedBox(width: 8),
                Text('Stone Stellar', style: AppTextStyles.captionSemibold),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            AppCard(
              title: "Schedule",
              description: "Easily schedule event/games then find like minded players for battle.",
              illustration: AppImage(
                'assets/images/card1.png',
                width: 100,
                height: 100,
                fit: BoxFit.contain,
                cacheWidth: 260,
              ),
              onTap: () => Navigator.push(
                context,
                AppRoutes.route(
                  AppRoutes.scheduleGame,
                  const ScheduleGameScreen(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            AppCard(
              title: "Statistics",
              description:
                  "All data from previous and upcoming games can be found here",
              illustration: AppImage(
                'assets/images/card2.png',
                width: 100,
                height: 100,
                fit: BoxFit.contain,
                cacheWidth: 260,
              ),
              onTap: () => Navigator.push(
                context,
                AppRoutes.route(AppRoutes.statistics, const StatisticsScreen()),
              ),
            ),
            const SizedBox(height: 16),
            AppCard(
              title: "Discover Combats",
              description:
                  "Find out what's new and complete challenges and earn cash",
              illustration: AppImage(
                'assets/images/card3.png',
                width: 100,
                height: 100,
                fit: BoxFit.contain,
                cacheWidth: 260,
              ),
              onTap: () => Navigator.push(
                context,
                AppRoutes.route(
                  AppRoutes.discoverCombats,
                  const DiscoverCombatsScreen(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            AppCard(
              title: "Message Players",
              description: "Find opponents and stay in touch with your team.",
              illustration: AppImage(
                'assets/images/card4.png',
                width: 100,
                height: 100,
                fit: BoxFit.contain,
                cacheWidth: 260,
              ),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Чат с игроками появится позже'),
                  ),
                );
              },
            ),
            SizedBox(height: MediaQuery.viewPaddingOf(context).bottom + 120),
          ],
        ),
      ),
    );
  }
}
