import 'package:flutter/material.dart';
import 'package:year_dots/core/constants/app_colors.dart';
import 'package:year_dots/domain/models/year_progress.dart';

/// Paints the whole wallpaper (background, dots and text) for the in-app
/// preview.
///
/// This mirrors `drawContent` in YearDotsWallpaperService.kt. Everything is
/// proportional to the canvas size, so keep the numbers in the two files equal.
class WallpaperPainter extends CustomPainter {
  final YearProgress progress;
  final AppTheme theme;

  WallpaperPainter({required this.progress, required this.theme});

  /// Position and size of the dot grid on a wallpaper of [size].
  static Rect gridRect(Size size, int totalDays, int columns) {
    final rows = (totalDays / columns).ceil();
    var cellWidth = size.width * 0.80 / columns;
    var cellHeight = cellWidth * 1.15;

    final maxHeight = size.height * 0.70;
    if (rows * cellHeight > maxHeight) {
      cellHeight = maxHeight / rows;
      cellWidth = cellHeight / 1.15;
    }

    return Rect.fromCenter(
      center: size.center(Offset.zero),
      width: columns * cellWidth,
      height: rows * cellHeight,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = theme.background);
    _paintDots(canvas, size);
    if (theme.showText) _paintText(canvas, size);
  }

  void _paintDots(Canvas canvas, Size size) {
    final columns = theme.gridColumns;
    final rows = (progress.totalDays / columns).ceil();
    final grid = gridRect(size, progress.totalDays, columns);
    final cellWidth = grid.width / columns;
    final cellHeight = grid.height / rows;
    final dotRadius = cellWidth * 0.35;
    final paint = Paint();

    for (int day = 1; day <= progress.totalDays; day++) {
      final index = day - 1;
      final center = Offset(
        grid.left + (index % columns + 0.5) * cellWidth,
        grid.top + (index ~/ columns + 0.5) * cellHeight,
      );

      if (day < progress.dayOfYear) {
        paint.color = theme.dotPassed;
      } else if (day == progress.dayOfYear) {
        paint.color = theme.dotToday;
      } else {
        paint.color = theme.dotFuture;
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
      text: TextSpan(text: progress.monthName, style: _style(large, secondary)),
    );
    _paintCentered(
      canvas,
      size,
      baseline: size.height * 0.93,
      text: TextSpan(children: [
        TextSpan(
          text: "${progress.dayOfYear} / ${progress.totalDays}",
          style: _style(large, theme.dotToday, weight: FontWeight.bold),
        ),
        TextSpan(
          text: "   ${progress.daysLeft} left",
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
    painter.paint(canvas, Offset((size.width - painter.width) / 2, baseline - ascent));
    painter.dispose();
  }

  @override
  bool shouldRepaint(covariant WallpaperPainter oldDelegate) {
    return oldDelegate.progress.dayOfYear != progress.dayOfYear ||
        oldDelegate.progress.totalDays != progress.totalDays ||
        oldDelegate.theme != theme;
  }
}
