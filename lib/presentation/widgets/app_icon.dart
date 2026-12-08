import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// Отображает PNG-иконку из assets/icons с безопасным fallback.
///
/// Назначение: использовать иконки из Figma-макета вместо системных там,
/// где это требуется критериями и дизайном.
///
/// Дата создания: 07-12-2026
/// Автор создания: 7
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.assetPath, {
    super.key,
    this.size = 24,
    this.color,
    this.fallback,
    this.fallbackColor,
  });

  final String assetPath;
  final double size;
  final Color? color;
  final IconData? fallback;
  final Color? fallbackColor;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      width: size,
      height: size,
      color: color,
      colorBlendMode: color == null ? null : BlendMode.srcIn,
      errorBuilder: (context, error, stackTrace) {
        return Icon(
          fallback ?? Icons.circle_outlined,
          size: size,
          color: fallbackColor ?? color ?? AppColors.white,
        );
      },
    );
  }
}
