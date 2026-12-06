import 'package:flutter/material.dart';
import 'package:network_layer/network_layer.dart';
import 'package:ui_kit/ui_kit.dart';

import 'discover_combats_screen.dart';
import 'landing_screen.dart';
import 'player_information_screen.dart';
import 'statistics_screen.dart';

/// Корневой экран с постоянной нижней навигацией по пяти вкладкам.
///
/// Назначение: сохранять нижнюю панель между вкладками, чтобы выступ плавно
/// перемещался к активной вкладке без пересоздания экрана.
///
/// Дата создания: 06-12-2026
/// Автор создания: 7
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialIndex = 2});

  final int initialIndex;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const List<Widget> _tabs = <Widget>[
    StatisticsScreen(),
    DiscoverCombatsScreen(),
    LandingScreen(),
    _ChatTab(),
    PlayerInformationScreen(isCurrentUser: true),
  ];

  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex >= 0 && widget.initialIndex < _tabs.length
        ? widget.initialIndex
        : 2;
    AppLogger.info('MainShell', 'Жизненный цикл', 'Открыта вкладка $_index');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: AppBottomBar(
        currentIndex: _index,
        onTap: (int index) {
          if (index == _index) return;
          AppLogger.debug('MainShell', 'Навигация', 'Открыта вкладка $index');
          setState(() => _index = index);
        },
      ),
    );
  }
}

/// Заглушка вкладки Chat до появления полноценного чата.
///
/// Дата создания: 06-12-2026
/// Автор создания: 7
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
      body: Center(
        child: Text(
          'Chat will be available soon',
          style: AppTextStyles.captionRegular.copyWith(
            color: AppColors.description,
          ),
        ),
      ),
    );
  }
}
