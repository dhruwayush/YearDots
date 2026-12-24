import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:year_dots/core/constants/app_theme.dart';
import 'package:year_dots/domain/models/countdown.dart';
import 'package:year_dots/domain/models/special_day.dart';
import 'package:year_dots/presentation/viewmodels/home_viewmodel.dart';

import 'fake_native.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    fakeNative();
  });

  testWidgets('moves to the next day at midnight while open', (tester) async {
    var now = DateTime(2026, 12, 31, 23, 59, 30);
    final vm = HomeViewModel(now: () => now);
    expect(vm.progress.day, 365);

    now = DateTime(2027, 1, 1);
    await tester.pump(const Duration(seconds: 30));
    expect(vm.progress.day, 1);

    vm.dispose();
  });

  testWidgets('updates when the app is brought back', (tester) async {
    var now = DateTime(2026, 3, 1, 12);
    final vm = HomeViewModel(now: () => now);
    expect(vm.progress.day, 60);

    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    now = DateTime(2026, 3, 3, 8);
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    expect(vm.progress.day, 62);

    vm.dispose();
  });

  testWidgets('restores everything that was saved', (tester) async {
    DateTime now() => DateTime(2026, 12, 24);
    final theme = AppTheme.defaults
        .withPreset(ThemePreset.all.last)
        .copyWith(dotPosition: DotPosition.bottom, dotSize: DotSize.small, showText: false);

    final first = HomeViewModel(now: now);
    await tester.pump();
    await first.setTheme(theme);
    await first.startCountdown(
        Countdown(title: 'Trip', start: DateTime(2026, 12, 20), end: DateTime(2026, 12, 29)));
    await first.setSpecialDays(
        [SpecialDay(name: 'Dad', date: DateTime(1960, 12, 25), yearly: true, color: Colors.black)]);
    first.dispose();

    final second = HomeViewModel(now: now);
    await tester.pump();
    expect(second.selectedTheme, theme);
    expect((second.progress.heading, second.progress.counter), ('TRIP', '5 / 10'));
    expect(second.progress.specialDots.keys, [6]);

    // The countdown is kept while the year is shown.
    await second.showYear();
    expect(second.progress.counter, '358 / 365');
    expect(second.countdown!.title, 'Trip');
    second.dispose();
  });

  testWidgets('keeps a theme saved by an older version', (tester) async {
    SharedPreferences.setMockInitialValues({
      'theme_id': 'custom_1768900000000',
      'theme_color': 0xFF00E676,
      'theme_style': 1,
      'theme_text_color': 0xFFFFFFFF,
      'theme_background': 0xFF000000,
      'theme_show_text': true,
      'theme_grid_columns': 19,
    });
    final vm = HomeViewModel();
    await tester.pump();
    expect(
      vm.selectedTheme,
      const AppTheme(
        background: Color(0xFF000000),
        dotToday: Color(0xFF00E676),
        dotStyle: DotStyle.square,
        gridColumns: 19,
      ),
    );
    vm.dispose();
  });

  testWidgets("uses the phone's month names", (tester) async {
    fakeNative({'monthNames': List.generate(12, (i) => 'M${i + 1}')});
    final vm = HomeViewModel(now: () => DateTime(2026, 5, 1));
    await tester.pump();
    expect(vm.progress.heading, 'M5');
    vm.dispose();
  });
}
