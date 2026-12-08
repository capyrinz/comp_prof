import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:network_layer/network_layer.dart';

import '../navigation/app_routes.dart';
import '../widgets/app_avatar.dart';
import 'combat_information_screen.dart';
import 'player_information_screen.dart';

/// Экран со списком всех игр (Discover Combats).
///
/// Дата создания: 15-11-2026
/// Автор создания: 7
class DiscoverCombatsScreen extends StatefulWidget {
  const DiscoverCombatsScreen({super.key});

  @override
  State<DiscoverCombatsScreen> createState() => _DiscoverCombatsScreenState();
}

class _DiscoverCombatsScreenState extends State<DiscoverCombatsScreen> {
  @override
  void initState() {
    super.initState();
    AppLogger.info(
      'DiscoverCombatsScreen',
      'Жизненный цикл',
      'Экран Discover Combats открыт (initState)',
    );
  }

  @override
  void dispose() {
    AppLogger.info(
      'DiscoverCombatsScreen',
      'Жизненный цикл',
      'Экран Discover Combats закрыт (dispose)',
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Шапка (Розовая)
            Container(
              color: AppColors.primary,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Discover\nCombats',
                          style: AppTextStyles.title2Semibold.copyWith(
                            color: AppColors.white,
                            height: 1.1,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'FILTER',
                          style: AppTextStyles.captionSemibold.copyWith(
                            color: AppColors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const TextField(
                        decoration: InputDecoration(
                          hintText: 'Search Combat',
                          prefixIcon: Icon(
                            Icons.search,
                            color: AppColors.primary,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Белая часть
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionHeader('Trending this week'),
                      _buildGameCard(
                        context,
                        'Darrell Steward',
                        'Guy Hawkins',
                        'Image',
                        '13:30 AM',
                      ),
                      _buildGameCard(
                        context,
                        'Darrell Steward',
                        'Guy Hawkins',
                        'Circle',
                        '13:30 AM',
                      ),

                      const SizedBox(height: 24),
                      _buildSectionHeader('Most Popular Players'),
                      GestureDetector(
                        onTap: () {
                          AppLogger.debug(
                            'DiscoverCombatsScreen',
                            'Навигация',
                            'Открыт профиль игрока Scott Brown',
                          );
                          Navigator.push(
                            context,
                            AppRoutes.route(
                              AppRoutes.playerInformation,
                              const PlayerInformationScreen(),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.primary),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const AppAvatar(radius: 16, highlighted: true),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Scott Brown',
                                    style: AppTextStyles.captionSemibold,
                                  ),
                                  Text(
                                    'Earned \$500',
                                    style: AppTextStyles.caption2Regular
                                        .copyWith(fontSize: 10),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),
                      _buildSectionHeader('Latest Combats'),
                      _buildGameCard(
                        context,
                        'Darrell Steward',
                        'Guy Hawkins',
                        'Image',
                        '13:30 AM',
                      ),
                      _buildGameCard(
                        context,
                        'Darrell Steward',
                        'Guy Hawkins',
                        'Circle',
                        '13:30 AM',
                      ),
                      SizedBox(
                        height: MediaQuery.viewPaddingOf(context).bottom + 120,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppTextStyles.captionSemibold),
          Text('See All', style: AppTextStyles.caption2Regular),
        ],
      ),
    );
  }

  Widget _buildGameCard(
    BuildContext context,
    String player1,
    String player2,
    String category,
    String time, {
    String? gameId,
  }) {
    final String resolvedGameId =
        gameId ?? '$category-${time.replaceAll(RegExp(r'[^0-9]'), '')}';
    return GestureDetector(
      onTap: () {
        AppLogger.debug(
          'DiscoverCombatsScreen',
          'Навигация',
          'Выбрана игра категории: $category',
        );
        Navigator.push(
          context,
          AppRoutes.route(
            AppRoutes.combatInformation,
            CombatInformationScreen(category: category, gameId: resolvedGameId),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.primary),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const AppAvatar(radius: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                'VS',
                style: AppTextStyles.captionSemibold.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
            const AppAvatar(radius: 16),

            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    player1,
                    style: AppTextStyles.caption2Regular,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'VS',
                    style: AppTextStyles.caption2Regular.copyWith(fontSize: 8),
                  ),
                  Text(
                    player2,
                    style: AppTextStyles.caption2Regular,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Date',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption2Regular.copyWith(
                      fontSize: 10,
                      color: AppColors.description,
                    ),
                  ),
                  Text(
                    time,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption2Regular.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Winning Price',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption2Regular.copyWith(
                      fontSize: 10,
                      color: AppColors.description,
                    ),
                  ),
                  Text(
                    '\$500',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption2Regular.copyWith(
                      fontSize: 10,
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
