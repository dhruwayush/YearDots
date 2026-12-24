import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';
import 'package:year_dots/core/constants/app_theme.dart';
import 'package:year_dots/main.dart';
import 'package:year_dots/presentation/painters/wallpaper_painter.dart';
import 'package:year_dots/presentation/screens/countdown_screen.dart';
import 'package:year_dots/presentation/screens/customizer_screen.dart';
import 'package:year_dots/presentation/screens/dashboard_screen.dart';
import 'package:year_dots/presentation/screens/settings_screen.dart';
import 'package:year_dots/presentation/screens/special_days_screen.dart';
import 'package:year_dots/presentation/viewmodels/home_viewmodel.dart';

import 'fake_native.dart';

/// Behaves like Android when no installed app can open the link.
class _NoAppLauncher extends UrlLauncherPlatform {
  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    throw PlatformException(code: 'ACTIVITY_NOT_FOUND');
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    fakeNative({'openLiveWallpaperPicker': false});
  });

  Widget app(Widget screen) => ChangeNotifierProvider(
        create: (_) => HomeViewModel(),
        child: MaterialApp(home: screen),
      );

  testWidgets('dashboard opens', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp());
    expect(find.text('YearDots'), findsOneWidget);
    expect(find.text('Set Live Wallpaper'), findsOneWidget);
  });

  for (final size in const [Size(360, 640), Size(360, 800), Size(412, 915)]) {
    testWidgets('preview keeps a phone shape at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(app(const CustomizerScreen()));
      final preview = tester.getRect(find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is WallpaperPainter,
      ));
      expect(preview.height / preview.width, closeTo(19.5 / 9, 0.01));
    });
  }

  // DotRendererTest.kt checks the same numbers for the real wallpaper.
  test('dots are placed as on the real wallpaper', () {
    const phone = Size(1080, 2340);
    Rect grid(int days, AppTheme theme) => WallpaperPainter.grid(phone, days, theme).rect;

    // 80% of the width, unless the rows would then pass 70% of the height.
    expect(grid(365, const AppTheme(gridColumns: 19)).width, closeTo(864, 0.01));
    expect(grid(365, const AppTheme()).height, closeTo(1638, 0.01));

    const small = AppTheme(dotSize: DotSize.small);
    expect(grid(365, small).height, closeTo(1638 * 0.6, 0.01));
    expect(grid(365, small).center.dy, closeTo(1170, 0.01));
    expect(grid(365, small.copyWith(dotPosition: DotPosition.top)).top, closeTo(351, 0.01));
    expect(grid(365, small.copyWith(dotPosition: DotPosition.bottom)).bottom, closeTo(1989, 0.01));

    // Short countdowns use fewer columns.
    expect(WallpaperPainter.grid(phone, 10, const AppTheme()).columns, 4);
  });

  test('switching to a light background keeps the text readable', () {
    final light = AppTheme.defaults.withBackground(Colors.white);
    expect((light.textPrimary, light.dotPassed.r), (Colors.black, 0));
    // A text colour the user picked survives a change between dark backgrounds.
    final teal = AppTheme.defaults.copyWith(textPrimary: Colors.teal);
    expect(teal.withBackground(Colors.black).textPrimary, Colors.teal);
  });

  testWidgets('sets up a countdown', (tester) async {
    await tester.pumpWidget(app(const DashboardScreen()));
    await tester.ensureVisible(find.text('Countdown'));
    await tester.tap(find.text('Countdown'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Exam');
    expect(find.text('100 dots'), findsOneWidget);
    await tester.tap(find.text('Show Countdown'));
    await tester.pumpAndSettle();
    expect(find.text('Showing “Exam”'), findsOneWidget);
    expect(find.text('99'), findsOneWidget); // days left

    await tester.tap(find.text('Countdown'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show the Year Instead'));
    await tester.pumpAndSettle();
    expect(find.text('Showing “Exam”'), findsNothing);
    expect(find.byType(CountdownScreen), findsNothing);
  });

  testWidgets('adds, edits and deletes a special day', (tester) async {
    await tester.pumpWidget(app(const SpecialDaysScreen()));
    await tester.tap(find.text('Add Day'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Diwali');
    await tester.tap(find.byTooltip('Orange'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Diwali'), findsOneWidget);

    await tester.tap(find.text('Diwali'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Holi');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Diwali'), findsNothing);

    await tester.tap(find.byTooltip('Delete Holi'));
    await tester.pumpAndSettle();
    expect(find.text('Holi'), findsNothing);
  });

  testWidgets("says so when the wallpaper picker can't open", (tester) async {
    await tester.pumpWidget(app(const DashboardScreen()));
    await tester.ensureVisible(find.text('Set Live Wallpaper'));
    await tester.tap(find.text('Set Live Wallpaper'));
    await tester.pump();
    expect(find.textContaining("Couldn't open the wallpaper picker"), findsOneWidget);
  });

  testWidgets('says so when no UPI app is installed', (tester) async {
    UrlLauncherPlatform.instance = _NoAppLauncher();
    await tester.pumpWidget(app(const SettingsScreen()));

    await tester.ensureVisible(find.text('Support via UPI'));
    await tester.tap(find.text('Support via UPI'));
    await tester.pump();
    expect(find.text('No UPI app found on this phone.'), findsOneWidget);
  });
}
