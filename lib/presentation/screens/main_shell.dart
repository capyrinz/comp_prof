import 'dart:async';

import 'package:flutter/material.dart';
import 'package:network_layer/network_layer.dart';
import 'package:ui_kit/ui_kit.dart';

import '../di/dependency_scope.dart';
import '../navigation/app_routes.dart';
import '../widgets/app_icon.dart';
import 'discover_combats_screen.dart';
import 'landing_screen.dart';
import 'player_information_screen.dart';
import 'schedule_game_screen.dart';
import 'side_menu.dart';
import 'statistics_screen.dart';

/// Корневой экран с постоянной нижней навигацией по пяти вкладкам.
///
/// Назначение: хранить активную вкладку и показывать единый bottom bar.
///
/// Дата создания: 06-12-2026
/// Автор создания: 7
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialIndex = 2});

  final int initialIndex;

  static MainShellState? of(BuildContext context) =>
      context.findAncestorStateOfType<MainShellState>();

  @override
  State<MainShell> createState() => MainShellState();
}

/// Состояние [MainShell] для открытия drawer из дочерних вкладок.
class MainShellState extends State<MainShell> {
  static const List<Widget> _tabs = <Widget>[
    StatisticsScreen(),
    DiscoverCombatsScreen(),
    LandingScreen(),
    _ChatTab(),
    PlayerInformationScreen(isCurrentUser: true),
  ];

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex >= 0 && widget.initialIndex < _tabs.length
        ? widget.initialIndex
        : 2;
    AppLogger.info('MainShell', 'Жизненный цикл', 'Открыта вкладка $_index');
  }

  /// Возвращает имя маршрута для восстановления выбранной вкладки.
  String _routeForTab(int index) => switch (index) {
    0 => AppRoutes.statistics,
    1 => AppRoutes.discoverCombats,
    3 => AppRoutes.chat,
    4 => AppRoutes.playerInformation,
    _ => AppRoutes.landing,
  };

  /// Открывает боковое меню.
  void openDrawer() => _scaffoldKey.currentState?.openDrawer();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      extendBody: true,
      drawer: const SideMenu(),
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: AppBottomBar(
        currentIndex: _index,
        onTap: (int index) {
          if (index == 2) {
            AppLogger.debug('MainShell', 'Навигация', 'Открыт Schedule Game');
            if (_index != 2) setState(() => _index = 2);
            Navigator.push(
              context,
              AppRoutes.route(
                AppRoutes.scheduleGame,
                const ScheduleGameScreen(),
              ),
            );
            return;
          }
          if (index == _index) return;
          AppLogger.debug('MainShell', 'Навигация', 'Открыта вкладка $index');
          setState(() => _index = index);
          unawaited(
            DependencyScope.of(context).sessionRepository
                .saveLastScreen(_routeForTab(index)),
          );
        },
        items: <AppBottomBarItem>[
          AppBottomBarItem(
            icon: Icons.bar_chart,
            label: 'Statistics',
            index: 0,
            iconBuilder: (color, size) => AppIcon(
              'assets/icons/statIcon.png',
              size: size,
              color: color,
              fallback: Icons.bar_chart,
            ),
          ),
          AppBottomBarItem(
            icon: Icons.location_on_outlined,
            label: 'Discover',
            index: 1,
            iconBuilder: (color, size) => AppIcon(
              'assets/icons/locationIcon.png',
              size: size,
              color: color,
              fallback: Icons.location_on_outlined,
            ),
          ),
          AppBottomBarItem(
            icon: Icons.calendar_month_outlined,
            label: 'Schedule',
            index: 2,
            iconBuilder: (color, size) => AppIcon(
              'assets/icons/scheduleIcon.png',
              size: size,
              color: color,
              fallback: Icons.calendar_month_outlined,
            ),
          ),
          AppBottomBarItem(
            icon: Icons.chat_bubble_outline,
            label: 'Chat',
            index: 3,
            iconBuilder: (color, size) => AppIcon(
              'assets/icons/chatIcon.png',
              size: size,
              color: color,
              fallback: Icons.chat_bubble_outline,
            ),
          ),
          AppBottomBarItem(
            icon: Icons.person_outline,
            label: 'Profile',
            index: 4,
            iconBuilder: (color, size) => AppIcon(
              'assets/icons/profileIcon.png',
              size: size,
              color: color,
              fallback: Icons.person_outline,
            ),
          ),
        ],
      ),
    );
  }
}

/// Заглушка вкладки Chat до появления полноценного чата.
class _ChatTab extends StatelessWidget {
  const _ChatTab();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        title: Text(
          'Chat',
          style: AppTextStyles.title3Semibold.copyWith(
            color: AppColors.primary,
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewPaddingOf(context).bottom + 120,
        ),
        child: Center(
          child: Text(
            'Chat will be available soon',
            style: AppTextStyles.captionRegular.copyWith(
              color: AppColors.description,
            ),
          ),
        ),
      ),
    );
  }
}
