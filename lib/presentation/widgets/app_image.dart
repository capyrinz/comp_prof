import 'package:flutter/material.dart';
import 'package:network_layer/network_layer.dart';

/// Универсальный виджет отображения PNG-иллюстраций из assets.
///
/// Назначение: единая точка загрузки картинок с кэшированием Flutter,
/// ограничением декодируемого размера и безопасным поведением при
/// отсутствии ассета, чтобы приложение не падало в рантайме.
///
/// Дата создания: 06-12-2026
/// Автор создания: 7
class AppImage extends StatelessWidget {
  const AppImage(
    this.assetPath, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.cacheWidth,
  });

  /// Путь к PNG-ассету, зарегистрированному в pubspec.yaml.
  final String assetPath;

  final double? width;
  final double? height;
  final BoxFit fit;

  /// Ширина декодирования для экономии памяти на больших экранах.
  final int? cacheWidth;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      width: width,
      height: height,
      fit: fit,
      cacheWidth: cacheWidth,
      errorBuilder: (BuildContext context, Object error, StackTrace? stack) {
        AppLogger.error(
          'AppImage',
          'Ассеты',
          'Не удалось загрузить $assetPath: $error',
        );
        return SizedBox(width: width, height: height);
      },
    );
  }
}
