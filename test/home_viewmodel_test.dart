import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:year_dots/presentation/viewmodels/home_viewmodel.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('moves to the next day at midnight while open', (tester) async {
    var now = DateTime(2026, 12, 31, 23, 59, 30);
    final vm = HomeViewModel(now: () => now);
    expect(vm.yearProgress.dayOfYear, 365);

    now = DateTime(2027, 1, 1);
    await tester.pump(const Duration(seconds: 30));
    expect(vm.yearProgress.dayOfYear, 1);

    vm.dispose();
  });

  testWidgets('updates when the app is brought back', (tester) async {
    var now = DateTime(2026, 3, 1, 12);
    final vm = HomeViewModel(now: () => now);
    expect(vm.yearProgress.dayOfYear, 60);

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
    expect(vm.yearProgress.dayOfYear, 62);

    await tester.pump(); // let the saved theme finish loading
    vm.dispose();
  });
}
