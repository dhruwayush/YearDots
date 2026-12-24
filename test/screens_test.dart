import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';
import 'package:year_dots/main.dart';
import 'package:year_dots/presentation/painters/wallpaper_painter.dart';
import 'package:year_dots/presentation/screens/customizer_screen.dart';
import 'package:year_dots/presentation/screens/settings_screen.dart';
import 'package:year_dots/presentation/viewmodels/home_viewmodel.dart';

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
  setUp(() => SharedPreferences.setMockInitialValues({}));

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

  test('dots are sized as on the real wallpaper', () {
    const phone = Size(1080, 2340);
    // 80% of the width, unless the rows would then pass 70% of the height.
    expect(WallpaperPainter.gridRect(phone, 365, 19).width, closeTo(864, 0.01));
    expect(WallpaperPainter.gridRect(phone, 365, 15).height, closeTo(1638, 0.01));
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
