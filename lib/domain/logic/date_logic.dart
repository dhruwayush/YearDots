import 'dart:math' as math;
import 'dart:ui';

import 'package:year_dots/domain/models/countdown.dart';
import 'package:year_dots/domain/models/dot_progress.dart';
import 'package:year_dots/domain/models/special_day.dart';

/// Mirrored by DotProgress.kt, which does the same for the wallpaper and widget.
class DateLogic {
  static const List<String> englishMonths = [
    "JANUARY", "FEBRUARY", "MARCH", "APRIL", "MAY", "JUNE",
    "JULY", "AUGUST", "SEPTEMBER", "OCTOBER", "NOVEMBER", "DECEMBER"
  ];

  /// The calendar date in UTC, where every day is exactly 24 hours. Local
  /// midnights can be 23 or 25 hours apart when daylight saving changes.
  static DateTime dateOnly(DateTime date) => DateTime.utc(date.year, date.month, date.day);

  static int daysBetween(DateTime from, DateTime to) =>
      dateOnly(to).difference(dateOnly(from)).inDays;

  /// "2026-12-31"
  static String format(DateTime date) => dateOnly(date).toIso8601String().substring(0, 10);

  static DotProgress calculateProgress(
    DateTime now, {
    Countdown? countdown,
    List<SpecialDay> specialDays = const [],
    List<String> monthNames = englishMonths,
  }) {
    final start = countdown?.start ?? DateTime.utc(now.year, 1, 1);
    final end = countdown?.end ?? DateTime.utc(now.year, 12, 31);
    final totalDays = daysBetween(start, end) + 1;

    final specialDots = <int, Color>{};
    for (final special in specialDays) {
      final dates = special.yearly
          ? [for (var year = start.year; year <= end.year; year++) _inYear(special.date, year)]
          : [special.date];
      for (final date in dates) {
        final dot = daysBetween(start, date) + 1;
        if (dot >= 1 && dot <= totalDays) specialDots[dot] = special.color;
      }
    }

    return DotProgress(
      heading: countdown?.title.toUpperCase() ?? monthNames[now.month - 1],
      totalDays: totalDays,
      today: daysBetween(start, now) + 1,
      specialDots: specialDots,
    );
  }

  /// The same date in another year. 29 February becomes the 28th if needed.
  static DateTime _inYear(DateTime date, int year) {
    final lastOfMonth = DateTime.utc(year, date.month + 1, 0).day;
    return DateTime.utc(year, date.month, math.min(date.day, lastOfMonth));
  }
}
