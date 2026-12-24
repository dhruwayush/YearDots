import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:year_dots/core/constants/app_colors.dart';
import 'package:year_dots/domain/logic/date_logic.dart';
import 'package:year_dots/domain/models/year_progress.dart';

class HomeViewModel extends ChangeNotifier {
  final DateTime Function() _now;
  late final AppLifecycleListener _lifecycleListener;
  Timer? _midnightTimer;
  late YearProgress _yearProgress;
  AppTheme _selectedTheme = AppTheme.defaults;
  ThemeMode _themeMode = ThemeMode.dark;

  YearProgress get yearProgress => _yearProgress;
  AppTheme get selectedTheme => _selectedTheme;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  HomeViewModel({DateTime Function() now = DateTime.now}) : _now = now {
    refresh();
    _loadTheme();
    // Timers don't run while the phone sleeps, so also check on return.
    _lifecycleListener = AppLifecycleListener(onResume: refresh);
  }

  /// Recalculates the day, and schedules the next update for midnight.
  void refresh() {
    final now = _now();
    _yearProgress = DateLogic.calculateProgress(now);
    notifyListeners();

    final midnight = DateTime(now.year, now.month, now.day + 1);
    _midnightTimer?.cancel();
    _midnightTimer = Timer(midnight.difference(now), refresh);
  }

  @override
  void dispose() {
    _midnightTimer?.cancel();
    _lifecycleListener.dispose();
    super.dispose();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final themeId = prefs.getString('theme_id') ?? 'default';
    
    // Load theme mode preference
    final isDark = prefs.getBool('app_dark_mode') ?? true;
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;

    if (themeId.startsWith('custom_')) {
        // Reconstruct custom theme
        final colorValue = prefs.getInt('theme_color') ?? AppColors.primary.toARGB32();
        final styleIndex = prefs.getInt('theme_style') ?? 0;
        final textColorValue = prefs.getInt('theme_text_color');
        final bgColorValue = prefs.getInt('theme_background'); // New
        final showText = prefs.getBool('theme_show_text') ?? true;
        final gridColumns = prefs.getInt('theme_grid_columns') ?? 15;
        
        final base = AppTheme.defaults;
        
        Color textPrimary = base.textPrimary;
        Color textSecondary = base.textSecondary;
        if (textColorValue != null) {
            final col = Color(textColorValue);
            textPrimary = col;
            textSecondary = col.withValues(alpha: 0.6);
        }

        _selectedTheme = AppTheme(
           id: themeId,
           name: 'Custom',
           background: bgColorValue != null ? Color(bgColorValue) : base.background, // Use loaded bg
           surface: base.surface,
           dotPassed: base.dotPassed,
           dotToday: Color(colorValue),
           dotFuture: base.dotFuture,
           textPrimary: textPrimary,
           textSecondary: textSecondary,
           dotStyle: DotStyle.values[styleIndex],
           showText: showText,
           gridColumns: gridColumns,
        );
    } else {
        _selectedTheme = AppTheme.fromId(themeId);
    }
    notifyListeners();
  }

  Future<void> setTheme(AppTheme theme) async {
    _selectedTheme = theme;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme_id', theme.id);
    
    // Save custom properties if it's a custom theme
    if (theme.id.startsWith('custom_')) {
        await prefs.setInt('theme_color', theme.dotToday.toARGB32());
        await prefs.setInt('theme_style', theme.dotStyle.index);
        await prefs.setInt('theme_text_color', theme.textPrimary.toARGB32());
        await prefs.setInt('theme_background', theme.background.toARGB32()); // New
        await prefs.setBool('theme_show_text', theme.showText);
        await prefs.setInt('theme_grid_columns', theme.gridColumns);
    }
  }
  
  Future<void> toggleThemeMode() async {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('app_dark_mode', _themeMode == ThemeMode.dark);
  }
}
