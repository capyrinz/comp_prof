import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Отрисовывает поле пазла Image одним вызовом отрисовки изображения.
///
/// Назначение: исключить создание девяти отдельных Image.asset, которые
/// декодировали одну и ту же картинку девять раз и вызывали падение на телефоне.
/// Изображение уже ограничено по размеру через [ResizeImage], здесь оно
/// обрезается по центру в квадрат и делится на 3x3 фрагмента.
///
/// Дата создания: 24-11-2026
/// Автор создания: 7
class PuzzlePainter extends CustomPainter {
  const PuzzlePainter({
    required this.image,
    required this.pieces,
    this.gap = 2,
  });

  final ui.Image image;
  final List<int> pieces;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final double side = size.shortestSide;
    final Offset origin = Offset(
      (size.width - side) / 2,
      (size.height - side) / 2,
    );
    final double tile = side / 3;
    final double cropSide = image.width < image.height
        ? image.width.toDouble()
        : image.height.toDouble();
    final Rect crop = Rect.fromCenter(
      center: Offset(image.width / 2, image.height / 2),
      width: cropSide,
      height: cropSide,
    );

    final Paint imagePaint = Paint()..filterQuality = FilterQuality.medium;
    final Paint emptyPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.08)
      ..style = PaintingStyle.fill;

    for (int index = 0; index < 9; index++) {
      final Rect destination = Rect.fromLTWH(
        origin.dx + (index % 3) * tile + gap / 2,
        origin.dy + (index ~/ 3) * tile + gap / 2,
        tile - gap,
        tile - gap,
      );

      final int value = pieces[index];
      if (value == 0) {
        canvas.drawRect(destination, emptyPaint);
        continue;
      }

      final int imageIndex = value - 1;
      final double sourceTile = cropSide / 3;
      final Rect source = Rect.fromLTWH(
        crop.left + (imageIndex % 3) * sourceTile,
        crop.top + (imageIndex ~/ 3) * sourceTile,
        sourceTile,
        sourceTile,
      );
      canvas.drawImageRect(image, source, destination, imagePaint);

      final TextPainter numberPainter = TextPainter(
        text: TextSpan(
          text: '$value',
          style: TextStyle(
            color: Colors.white,
            fontSize: tile * 0.18,
            fontWeight: FontWeight.bold,
            shadows: const <Shadow>[
              Shadow(blurRadius: 4, color: Colors.black54),
            ],
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout();
      numberPainter.paint(
        canvas,
        destination.topLeft +
            Offset(
              (destination.width - numberPainter.width) / 2,
              destination.height - numberPainter.height - gap * 2,
            ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant PuzzlePainter oldDelegate) {
    if (!identical(oldDelegate.image, image)) return true;
    if (oldDelegate.gap != gap) return true;
    if (oldDelegate.pieces.length != pieces.length) return true;
    for (int i = 0; i < pieces.length; i++) {
      if (oldDelegate.pieces[i] != pieces[i]) return true;
    }
    return false;
  }
}
