import 'package:flutter/material.dart';
import 'package:year_dots/core/constants/app_colors.dart';
import 'package:year_dots/core/constants/app_theme.dart';
import 'package:year_dots/domain/models/dot_progress.dart';
import 'package:year_dots/presentation/painters/wallpaper_painter.dart';

class PhoneFramePreview extends StatelessWidget {
  final DotProgress progress;
  final AppTheme theme;

  const PhoneFramePreview({
    super.key,
    required this.progress,
    required this.theme,
  });

  // The phone is laid out once at this size and scaled to fit, so it keeps its
  // shape however little room there is.
  static const double _bezel = 8;
  static const Size _screen = Size(244, 244 * 19.5 / 9);

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      child: Container(
        width: _screen.width + _bezel * 2,
        height: _screen.height + _bezel * 2,
        decoration: BoxDecoration(
          color: AppColors.surfaceDarker,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: AppColors.surfaceDark, width: _bezel),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 20, offset: const Offset(0, 10))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: WallpaperPainter(progress: progress, theme: theme),
                ),
              ),

              // Status bar, notch and glass reflection
              Positioned(
                top: 12, left: 24,
                child: Text(
                  "9:41",
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(color: (theme.isLight ? Colors.black : Colors.white).withValues(alpha: 0.7), fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              Align(
                alignment: Alignment.topCenter,
                child: Container(
                  width: _screen.width * 0.4, height: 24,
                  decoration: const BoxDecoration(color: Colors.black, borderRadius: BorderRadius.vertical(bottom: Radius.circular(16))),
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topRight, end: Alignment.bottomLeft,
                      colors: [Colors.white.withValues(alpha: 0.05), Colors.transparent, Colors.transparent],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
