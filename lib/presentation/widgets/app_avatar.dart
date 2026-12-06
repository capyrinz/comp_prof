import 'dart:io';

import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import 'app_image.dart';

/// Круглый аватар игрока с общим дефолтным изображением из макета.
///
/// Назначение: заменить иконки-заглушки на `avatarDefault.png`, показать
/// загруженный пользователем файл и выделить профиль Scott Brown тонкой
/// розовой обводкой.
///
/// Дата создания: 06-12-2026
/// Автор создания: 7
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    this.radius = 16,
    this.imagePath,
    this.highlighted = false,
  });

  /// Путь к дефолтной картинке аватара.
  static const String defaultAsset = 'assets/images/avatarDefault.png';

  final double radius;

  /// Путь к локально сохранённому файлу аватара, если он есть.
  final String? imagePath;

  /// Включает розовую обводку (только для Scott Brown).
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final double size = radius * 2;
    final Widget defaultAvatar = AppImage(
      defaultAsset,
      width: size,
      height: size,
      fit: BoxFit.cover,
      cacheWidth: (size * 3).round(),
    );

    final Widget avatar = ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: imagePath == null || imagePath!.isEmpty
            ? defaultAvatar
            : Image.file(
                File(imagePath!),
                fit: BoxFit.cover,
                cacheWidth: (size * 3).round(),
                errorBuilder:
                    (BuildContext context, Object error, StackTrace? stack) {
                      return defaultAvatar;
                    },
              ),
      ),
    );

    if (!highlighted) return avatar;

    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primary, width: 2),
      ),
      child: avatar,
    );
  }
}
