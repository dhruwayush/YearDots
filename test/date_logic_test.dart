import 'package:flutter_test/flutter_test.dart';
import 'package:year_dots/domain/logic/date_logic.dart';

void main() {
  test('first and last day of a normal year', () {
    final first = DateLogic.calculateProgress(DateTime(2026, 1, 1));
    expect((first.dayOfYear, first.totalDays, first.daysLeft, first.monthName), (1, 365, 364, 'JANUARY'));

    final last = DateLogic.calculateProgress(DateTime(2026, 12, 31, 23, 59));
    expect((last.dayOfYear, last.daysLeft, last.progressPercent), (365, 0, 100));
  });

  test('leap year', () {
    final p = DateLogic.calculateProgress(DateTime(2028, 12, 31));
    expect((p.dayOfYear, p.totalDays), (366, 366));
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
          expect(DateLogic.calculateProgress(now).dayOfYear, expected, reason: '$now');
        }
      }
    }
  });
}
