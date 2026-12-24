import 'dart:ui';

/// Which dots to draw for a given day.
class DotProgress {
  /// Month name, or the countdown's title.
  final String heading;
  final int totalDays;

  /// 1-based dot for today; 0 or less before the start, past [totalDays] after
  /// the end.
  final int today;

  /// Dot number to colour.
  final Map<int, Color> specialDots;

  DotProgress({
    required this.heading,
    required this.totalDays,
    required this.today,
    this.specialDots = const {},
  });

  /// Days completed, counting today.
  int get day => today.clamp(0, totalDays);

  int get daysLeft => (totalDays - today).clamp(0, totalDays);

  /// Rounded down, so it only reaches 100 on the last day.
  int get percent => day * 100 ~/ totalDays;

  String get counter => '$day / $totalDays';

  String get status {
    if (today < 1) return 'starts in ${1 - today}';
    if (today > totalDays) return 'finished';
    return '$daysLeft left';
  }
}
