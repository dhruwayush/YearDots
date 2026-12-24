import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:year_dots/core/constants/app_theme.dart';
import 'package:year_dots/domain/models/dot_progress.dart';

/// Paints the whole wallpaper (background, dots and text) for the in-app
/// preview.
///
/// This mirrors `drawWallpaper` in DotRenderer.kt. Everything is
/// proportional to the canvas size, so keep the numbers in the two files equal.
class WallpaperPainter extends CustomPainter {
  final DotProgress progress;
  final AppTheme theme;

  WallpaperPainter({required this.progress, required this.theme});

  /// Where the dots go on a wallpaper of [size], and in how many columns.
  static ({Rect rect, int columns, int rows}) grid(Size size, int totalDays, AppTheme theme) {
    // Short countdowns get fewer columns, so they don't end up as one thin line.
    final columns = math.min(theme.gridColumns, math.sqrt(totalDays * 1.5).ceil());
    final rows = (totalDays / columns).ceil();
    final scale = theme.dotSize.scale;

    var cellWidth = size.width * 0.80 * scale / columns;
    var cellHeight = cellWidth * 1.15;
    final maxHeight = size.height * 0.70 * scale;
    if (rows * cellHeight > maxHeight) {
      cellHeight = maxHeight / rows;
      cellWidth = cellHeight / 1.15;
    }

    // The top and bottom 15% are kept free for text.
    final width = columns * cellWidth;
    final height = rows * cellHeight;
    final spare = size.height * 0.70 - height;
    final top = size.height * 0.15 + spare * theme.dotPosition.index / 2;
    return (
      rect: Rect.fromLTWH((size.width - width) / 2, top, width, height),
      columns: columns,
      rows: rows,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = theme.background);
    _paintDots(canvas, size);
    if (theme.showText) _paintText(canvas, size);
  }

  void _paintDots(Canvas canvas, Size size) {
    final (rect: area, :columns, :rows) = grid(size, progress.totalDays, theme);
    final cellWidth = area.width / columns;
    final cellHeight = area.height / rows;
    final dotRadius = cellWidth * 0.35;
    final paint = Paint();

    for (int day = 1; day <= progress.totalDays; day++) {
      final index = day - 1;
      final center = Offset(
        area.left + (index % columns + 0.5) * cellWidth,
        area.top + (index ~/ columns + 0.5) * cellHeight,
      );

      final special = progress.specialDots[day];
      if (day == progress.today) {
        paint.color = theme.dotToday;
      } else if (special != null) {
        paint.color = day < progress.today ? special.withValues(alpha: special.a * 0.5) : special;
      } else {
        paint.color = day < progress.today ? theme.dotPassed : theme.dotFuture;
      }

      if (theme.dotStyle == DotStyle.round) {
        canvas.drawCircle(center, dotRadius, paint);
      } else {
        final rect = Rect.fromCircle(center: center, radius: dotRadius);
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(dotRadius * 0.4)),
          paint,
        );
      }
    }
  }

  void _paintText(Canvas canvas, Size size) {
    final large = size.width * 0.05;
    final small = size.width * 0.035;
    final secondary = theme.textSecondary;

    _paintCentered(
      canvas,
      size,
      baseline: size.height * 0.07 + large,
      text: TextSpan(text: progress.heading, style: _style(large, secondary)),
    );
    _paintCentered(
      canvas,
      size,
      baseline: size.height * 0.93,
      text: TextSpan(children: [
        TextSpan(
          text: progress.counter,
          style: _style(large, theme.dotToday, weight: FontWeight.bold),
        ),
        TextSpan(
          text: '   ${progress.status}',
          style: _style(small, secondary.withValues(alpha: secondary.a * 0.8)),
        ),
      ]),
    );
  }

  // Roboto is Android's "sans-serif"; letter spacing is 0.2em as on Android.
  TextStyle _style(double fontSize, Color color, {FontWeight weight = FontWeight.normal}) {
    return TextStyle(
      fontFamily: 'Roboto',
      fontSize: fontSize,
      color: color,
      fontWeight: weight,
      letterSpacing: fontSize * 0.2,
    );
  }

  void _paintCentered(Canvas canvas, Size size, {required double baseline, required TextSpan text}) {
    final painter = TextPainter(text: text, textDirection: TextDirection.ltr)..layout();
    final ascent = painter.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    canvas.save();
    canvas.translate(size.width / 2, baseline);
    canvas.scale(math.min(1, size.width * 0.9 / painter.width));
    painter.paint(canvas, Offset(-painter.width / 2, -ascent));
    canvas.restore();
    painter.dispose();
  }

  @override
  bool shouldRepaint(covariant WallpaperPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.theme != theme;
  }
}
