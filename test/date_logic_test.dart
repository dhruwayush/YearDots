import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:year_dots/domain/logic/date_logic.dart';
import 'package:year_dots/domain/models/countdown.dart';
import 'package:year_dots/domain/models/special_day.dart';

// DotProgressTest.kt checks the same cases for the wallpaper and widget.
void main() {
  const pink = Color(0xFFFF4081);

  test('first and last day of a normal year', () {
    final first = DateLogic.calculateProgress(DateTime(2026, 1, 1));
    expect((first.counter, first.status, first.heading), ('1 / 365', '364 left', 'JANUARY'));

    final last = DateLogic.calculateProgress(DateTime(2026, 12, 31, 23, 59));
    expect((last.counter, last.status), ('365 / 365', '0 left'));
  });

  test('leap year', () {
    expect(DateLogic.calculateProgress(DateTime(2028, 12, 31)).counter, '366 / 366');
  });

  test('100% only on the last day', () {
    expect(DateLogic.calculateProgress(DateTime(2026, 12, 30)).percent, 99);
    expect(DateLogic.calculateProgress(DateTime(2026, 12, 31)).percent, 100);
  });

  // Only meaningful in a zone with daylight saving, e.g.
  // TZ=America/New_York flutter test (and TZ=Australia/Sydney).
  test('the day is the same at every hour of the day', () {
    var expected = 0;
    for (var month = 1; month <= 12; month++) {
      for (var day = 1; day <= DateTime(2026, month + 1, 0).day; day++) {
        expected++;
        for (var hour = 0; hour < 24; hour++) {
          final now = DateTime(2026, month, day, hour, 30);
          expect(DateLogic.calculateProgress(now).day, expected, reason: '$now');
        }
      }
    }
  });

  test('countdown before, during and after', () {
    final countdown = Countdown(title: 'Exam', start: DateTime(2026, 12, 25), end: DateTime(2027, 1, 3));
    (String, String, String, int) at(DateTime now) {
      final p = DateLogic.calculateProgress(now, countdown: countdown);
      return (p.heading, p.counter, p.status, p.percent);
    }

    expect(at(DateTime(2026, 12, 23)), ('EXAM', '0 / 10', 'starts in 2', 0));
    expect(at(DateTime(2026, 12, 25)), ('EXAM', '1 / 10', '9 left', 10));
    expect(at(DateTime(2027, 1, 3)), ('EXAM', '10 / 10', '0 left', 100));
    expect(at(DateTime(2027, 1, 4)), ('EXAM', '10 / 10', 'finished', 100));
  });

  test('special days', () {
    Map<int, Color> dots(DateTime date, {required bool yearly, Countdown? countdown}) {
      return DateLogic.calculateProgress(
        DateTime(2026, 6, 1),
        countdown: countdown,
        specialDays: [SpecialDay(name: 'x', date: date, yearly: yearly, color: pink)],
      ).specialDots;
    }

    expect(dots(DateTime(1990, 1, 10), yearly: true), {10: pink});
    expect(dots(DateTime(1990, 1, 10), yearly: false), isEmpty);
    expect(dots(DateTime(2026, 1, 10), yearly: false), {10: pink});
    // 29 February shows on the 28th in other years.
    expect(dots(DateTime(2024, 2, 29), yearly: true), {59: pink});
    // Every matching day of a countdown that spans several years.
    final long = Countdown(title: '', start: DateTime(2026, 1, 1), end: DateTime(2027, 12, 31));
    expect(dots(DateTime(1990, 1, 10), yearly: true, countdown: long), {10: pink, 375: pink});
  });
}
