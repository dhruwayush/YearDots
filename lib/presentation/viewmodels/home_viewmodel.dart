import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:year_dots/core/constants/app_theme.dart';
import 'package:year_dots/data/services/native_service.dart';
import 'package:year_dots/domain/logic/date_logic.dart';
import 'package:year_dots/domain/models/countdown.dart';
import 'package:year_dots/domain/models/dot_progress.dart';
import 'package:year_dots/domain/models/special_day.dart';

/// App state. The saved values are also read by DotSettings.kt, which must use
/// the same keys and defaults.
class HomeViewModel extends ChangeNotifier {
  final DateTime Function() _now;
  late final AppLifecycleListener _lifecycleListener;
  Timer? _midnightTimer;
  bool _disposed = false;

  late DotProgress _progress;
  List<String> _monthNames = DateLogic.englishMonths;
  AppTheme _selectedTheme = AppTheme.defaults;
  ThemeMode _themeMode = ThemeMode.dark;
  Countdown? _countdown;
  bool _countdownOn = false;
  List<SpecialDay> _specialDays = const [];

  DotProgress get progress => _progress;
  AppTheme get selectedTheme => _selectedTheme;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  /// The last countdown saved, even while the year is shown instead.
  Countdown? get countdown => _countdown;
  bool get isCountdownOn => _countdownOn;
  List<SpecialDay> get specialDays => _specialDays;
  DateTime get today => DateLogic.dateOnly(_now());

  HomeViewModel({DateTime Function() now = DateTime.now}) : _now = now {
    refresh();
    _load();
    _loadMonthNames();
    // Timers don't run while the phone sleeps, so also check on return. The
    // phone's language may have changed by then too.
    _lifecycleListener = AppLifecycleListener(onResume: () {
      refresh();
      _loadMonthNames();
    });
  }

  /// Recalculates the dots, and schedules the next update for midnight.
  void refresh() {
    final now = _now();
    _progress = DateLogic.calculateProgress(
      now,
      countdown: _countdownOn ? _countdown : null,
      specialDays: _specialDays,
      monthNames: _monthNames,
    );
    notifyListeners();

    final midnight = DateTime(now.year, now.month, now.day + 1);
    _midnightTimer?.cancel();
    _midnightTimer = Timer(midnight.difference(now), refresh);
  }

  @override
  void dispose() {
    _disposed = true;
    _midnightTimer?.cancel();
    _lifecycleListener.dispose();
    super.dispose();
  }

  Future<void> _loadMonthNames() async {
    final names = await NativeService.monthNames();
    if (_disposed || names == null) return;
    _monthNames = names;
    refresh();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (_disposed) return;

    final isDark = prefs.getBool('app_dark_mode') ?? true;
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;

    // "default" can sit next to values left over from an older theme.
    if ((prefs.getString('theme_id') ?? 'default') != 'default') {
      Color? color(String key) {
        final value = prefs.getInt(key);
        return value == null ? null : Color(value);
      }

      T? choice<T>(String key, List<T> values) {
        final index = prefs.getInt(key);
        return index == null ? null : values.elementAtOrNull(index);
      }

      _selectedTheme = AppTheme.defaults.copyWith(
        background: color('theme_background'),
        dotToday: color('theme_color'),
        textPrimary: color('theme_text_color'),
        dotStyle: choice('theme_style', DotStyle.values),
        showText: prefs.getBool('theme_show_text'),
        gridColumns: prefs.getInt('theme_grid_columns'),
        dotPosition: choice('theme_dot_position', DotPosition.values),
        dotSize: choice('theme_dot_size', DotSize.values),
      );
    }

    _countdown = _decode(prefs, 'countdown', (json) => Countdown.fromJson(json));
    _countdownOn = _countdown != null && (prefs.getBool('countdown_on') ?? false);
    _specialDays = _decode(prefs, 'special_days', (json) {
          return [for (final day in json as List) SpecialDay.fromJson(day)];
        }) ??
        const [];
    refresh();
  }

  T? _decode<T>(SharedPreferences prefs, String key, T Function(dynamic json) fromJson) {
    final text = prefs.getString(key);
    if (text == null) return null;
    try {
      return fromJson(jsonDecode(text));
    } catch (e) {
      debugPrint('Ignoring unreadable $key: $e');
      return null;
    }
  }

  Future<void> setTheme(AppTheme theme) async {
    _selectedTheme = theme;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme_color', theme.dotToday.toARGB32());
    await prefs.setInt('theme_style', theme.dotStyle.index);
    await prefs.setInt('theme_text_color', theme.textPrimary.toARGB32());
    await prefs.setInt('theme_background', theme.background.toARGB32());
    await prefs.setBool('theme_show_text', theme.showText);
    await prefs.setInt('theme_grid_columns', theme.gridColumns);
    await prefs.setInt('theme_dot_position', theme.dotPosition.index);
    await prefs.setInt('theme_dot_size', theme.dotSize.index);
    await prefs.setString('theme_id', theme == AppTheme.defaults ? 'default' : 'custom');
    await NativeService.refreshWidgets();
  }

  Future<void> startCountdown(Countdown countdown) async {
    _countdown = countdown;
    _countdownOn = true;
    refresh();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('countdown', jsonEncode(countdown.toJson()));
    await prefs.setBool('countdown_on', true);
    await NativeService.refreshWidgets();
  }

  Future<void> showYear() async {
    _countdownOn = false;
    refresh();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('countdown_on', false);
    await NativeService.refreshWidgets();
  }

  Future<void> setSpecialDays(List<SpecialDay> days) async {
    _specialDays = List.unmodifiable(days);
    refresh();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('special_days', jsonEncode([for (final day in days) day.toJson()]));
    await NativeService.refreshWidgets();
  }

  Future<void> toggleThemeMode() async {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('app_dark_mode', _themeMode == ThemeMode.dark);
  }
}
