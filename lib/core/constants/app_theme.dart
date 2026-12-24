import 'package:flutter/material.dart';
import 'package:year_dots/core/constants/app_colors.dart';

// These are saved by index, so only add new values at the end.
enum DotStyle { round, square }

enum DotPosition { top, middle, bottom }

enum DotSize {
  small(0.6),
  medium(0.8),
  large(1.0);

  const DotSize(this.scale);
  final double scale;
}

/// How the wallpaper and widget look. Mirrored by DotSettings.kt.
@immutable
class AppTheme {
  final Color background;
  final Color dotToday;
  final Color textPrimary;
  final DotStyle dotStyle;
  final bool showText;
  final int gridColumns;
  final DotPosition dotPosition;
  final DotSize dotSize;

  const AppTheme({
    this.background = const Color(0xFF0F172A),
    this.dotToday = AppColors.primary,
    this.textPrimary = Colors.white,
    this.dotStyle = DotStyle.round,
    this.showText = true,
    this.gridColumns = 15,
    this.dotPosition = DotPosition.middle,
    this.dotSize = DotSize.large,
  });

  static const AppTheme defaults = AppTheme();

  bool get isLight => background.computeLuminance() > 0.5;

  // Dots that aren't highlighted are see-through black or white, whichever
  // shows up on the background.
  Color get _ink => isLight ? Colors.black : Colors.white;
  Color get dotPassed => _ink.withValues(alpha: 0.4);
  Color get dotFuture => _ink.withValues(alpha: 0.1);
  Color get textSecondary => textPrimary.withValues(alpha: 0.6);

  AppTheme copyWith({
    Color? background,
    Color? dotToday,
    Color? textPrimary,
    DotStyle? dotStyle,
    bool? showText,
    int? gridColumns,
    DotPosition? dotPosition,
    DotSize? dotSize,
  }) {
    return AppTheme(
      background: background ?? this.background,
      dotToday: dotToday ?? this.dotToday,
      textPrimary: textPrimary ?? this.textPrimary,
      dotStyle: dotStyle ?? this.dotStyle,
      showText: showText ?? this.showText,
      gridColumns: gridColumns ?? this.gridColumns,
      dotPosition: dotPosition ?? this.dotPosition,
      dotSize: dotSize ?? this.dotSize,
    );
  }

  /// Changes the background, and the text too if it would become unreadable.
  AppTheme withBackground(Color color) {
    final changed = copyWith(background: color);
    return changed.isLight == isLight ? changed : changed.copyWith(textPrimary: changed._ink);
  }

  /// Uses the preset's colours and keeps the layout.
  AppTheme withPreset(ThemePreset preset) => copyWith(
        background: preset.background,
        dotToday: preset.dotToday,
        textPrimary: preset.text,
      );

  bool matchesPreset(ThemePreset preset) => this == withPreset(preset);

  @override
  bool operator ==(Object other) =>
      other is AppTheme &&
      other.background == background &&
      other.dotToday == dotToday &&
      other.textPrimary == textPrimary &&
      other.dotStyle == dotStyle &&
      other.showText == showText &&
      other.gridColumns == gridColumns &&
      other.dotPosition == dotPosition &&
      other.dotSize == dotSize;

  @override
  int get hashCode => Object.hash(background, dotToday, textPrimary, dotStyle,
      showText, gridColumns, dotPosition, dotSize);
}

class ThemePreset {
  final String name;
  final Color background;
  final Color dotToday;
  final Color text;

  const ThemePreset(this.name, this.background, this.dotToday, this.text);

  static const List<ThemePreset> all = [
    ThemePreset('Midnight', Color(0xFF0F172A), AppColors.primary, Colors.white),
    ThemePreset('Black', Colors.black, Colors.white, Colors.white),
    ThemePreset('Forest', Color(0xFF0B2B1F), Color(0xFFA3E635), Color(0xFFE7F5E9)),
    ThemePreset('Ember', Color(0xFF231512), Color(0xFFFF6D00), Color(0xFFFFE8DC)),
    ThemePreset('Berry', Color(0xFF2A1030), Color(0xFFFF4081), Color(0xFFFCE4F1)),
    ThemePreset('Ocean', Color(0xFF06304A), Color(0xFFFFD740), Color(0xFFE1F5FE)),
    ThemePreset('Paper', Color(0xFFF7F3EA), Color(0xFFD84315), Color(0xFF3E2F25)),
    ThemePreset('Mint', Color(0xFFE3F4EC), Color(0xFF00796B), Color(0xFF12382F)),
  ];
}
