import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import 'app_icon.dart';

/// Результат закрытия успешного оверлея.
enum SuccessOverlayResult { primary, close }

/// Варианты успешных состояний из макета.
enum SuccessOverlayType {
  published(
    title: 'Published\nSuccessful',
    subtitle: 'Wanna change/edit your scheduled game before it begins?',
    buttonText: 'Statistics',
  ),
  joined(
    title: 'Successfully\nJoin Combat',
    subtitle: 'Wanna know more information about this tournament?',
    buttonText: 'Discover combats',
  ),
  winner(title: 'You Winner', subtitle: null, buttonText: 'Discover combats'),
  lose(
    title: 'You Lose',
    subtitle: null,
    buttonText: 'Discover combats',
    isSuccess: false,
  );

  const SuccessOverlayType({
    required this.title,
    required this.subtitle,
    required this.buttonText,
    this.isSuccess = true,
  });

  final String title;
  final String? subtitle;
  final String buttonText;
  final bool isSuccess;
}

/// Модальный оверлей успеха поверх размытого текущего экрана.
///
/// Назначение: показать результат действия без отдельной страницы и вернуть
/// вызывающему коду выбранное действие.
///
/// Дата создания: 07-12-2026
/// Автор создания: 7
class SuccessOverlay extends StatelessWidget {
  const SuccessOverlay({super.key, required this.type});

  final SuccessOverlayType type;

  /// Открывает оверлей и возвращает выбранное пользователем действие.
  static Future<SuccessOverlayResult?> show(
    BuildContext context,
    SuccessOverlayType type,
  ) {
    return showGeneralDialog<SuccessOverlayResult>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Success',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
          ) {
            return SuccessOverlay(type: type);
          },
      transitionBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
            Widget child,
          ) {
            return FadeTransition(opacity: animation, child: child);
          },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: ColoredBox(color: AppColors.primary.withValues(alpha: 0.55)),
          ),
          SafeArea(
            child: Stack(
              children: <Widget>[
                Positioned(
                  top: 8,
                  right: 8,
                  child: IconButton(
                    tooltip: 'Закрыть',
                    icon: const Icon(Icons.close, color: AppColors.white),
                    onPressed: () =>
                        Navigator.of(context).pop(SuccessOverlayResult.close),
                  ),
                ),
                Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 48,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          _buildBadge(),
                          const SizedBox(height: 24),
                          Text(
                            type.title,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.title2Semibold.copyWith(
                              color: AppColors.white,
                              height: 1.15,
                              fontSize: 32,
                            ),
                          ),
                          if (type.subtitle != null) ...<Widget>[
                            const SizedBox(height: 16),
                            Text(
                              type.subtitle!,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.captionRegular.copyWith(
                                color: AppColors.white.withValues(alpha: 0.82),
                                height: 1.4,
                              ),
                            ),
                          ],
                          const SizedBox(height: 40),
                          SizedBox(
                            width: 250,
                            child: AppButton(
                              text: type.buttonText,
                              onPressed: () =>
                                  Navigator.of(context)
                                      .pop(SuccessOverlayResult.primary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge() {
    if (type.isSuccess) {
      return AppIcon(
        'assets/icons/SuccessIcon.png',
        size: 120,
        fallback: Icons.check_circle,
        fallbackColor: AppColors.white,
      );
    }
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.white, width: 4),
      ),
      child: const Icon(Icons.close, size: 64, color: AppColors.white),
    );
  }
}
