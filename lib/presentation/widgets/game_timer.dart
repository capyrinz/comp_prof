import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// Таймер игры, перестраивающий только текст секунд.
///
/// Назначение: не перерисовывать всё игровое поле каждую секунду.
///
/// Дата создания: 24-11-2026
/// Автор создания: 7
class GameTimer extends StatelessWidget {
  const GameTimer({super.key, required this.seconds});

  final ValueNotifier<int> seconds;

  /// Форматирует секунды как `mm:ss` для логов и событий аналитики.
  static String format(int value) {
    final String minutes = (value ~/ 60).toString().padLeft(2, '0');
    final String tail = (value % 60).toString().padLeft(2, '0');
    return '$minutes:$tail';
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: seconds,
      builder: (BuildContext context, int value, Widget? child) {
        return AppTimer(time: format(value));
      },
    );
  }
}
