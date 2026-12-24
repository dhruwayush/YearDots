import 'package:year_dots/domain/models/year_progress.dart';

class DateLogic {
  static YearProgress calculateProgress([DateTime? at]) {
    final now = at ?? DateTime.now();

    // Count calendar days in UTC, where every day is exactly 24 hours. Local
    // midnights can be 23 or 25 hours apart when daylight saving changes.
    final today = DateTime.utc(now.year, now.month, now.day);
    final startOfYear = DateTime.utc(now.year, 1, 1);
    final nextYear = DateTime.utc(now.year + 1, 1, 1);

    final totalDays = nextYear.difference(startOfYear).inDays;
    final dayOfYear = today.difference(startOfYear).inDays + 1;

    const months = [
      "JANUARY", "FEBRUARY", "MARCH", "APRIL", "MAY", "JUNE",
      "JULY", "AUGUST", "SEPTEMBER", "OCTOBER", "NOVEMBER", "DECEMBER"
    ];

    return YearProgress(
      dayOfYear: dayOfYear,
      totalDays: totalDays,
      daysLeft: totalDays - dayOfYear,
      progressPercent: (dayOfYear / totalDays) * 100,
      monthName: months[now.month - 1],
    );
  }
}
