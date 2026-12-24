# YearDots

An Android live wallpaper and home screen widget that show the year, or a countdown to your own date, as a grid of dots, one per day.

## How it works

`lib/` is the Flutter app: a preview, the customizer, countdowns, special days and settings. It saves everything to shared preferences. The Kotlin code in `android/app/src/main/kotlin/com/yeardots/year_dots/` reads them and draws the wallpaper (`YearDotsWallpaperService.kt`) and widget (`YearDotsWidget.kt`).

The app's preview repeats the Kotlin logic in Dart, so change both together:

| Kotlin | Dart |
| --- | --- |
| `DotSettings.kt` (saved values, colours) | `home_viewmodel.dart`, `app_theme.dart` |
| `DotProgress.kt` (which dots) | `date_logic.dart` |
| `DotRenderer.kt` (drawing) | `wallpaper_painter.dart` |

The tests on both sides check the same cases.

`website/` is the static site, including the APK people download.

## Develop

```bash
flutter pub get
flutter analyze
flutter test
```

For the Android tests, build the app once (this creates `gradlew`), then:

```bash
cd android && ./gradlew :app:testDebugUnitTest
```

## Release

1. Raise `version` in `pubspec.yaml` and `appVersion` in `lib/core/constants/app_info.dart`. The number after `+` must go up every release.
2. Put your signing details in `android/key.properties` (never commit it).
3. Build the app bundle and upload `build/app/outputs/bundle/release/app-release.aab` in the Play Console:

   ```bash
   flutter build appbundle --release
   ```

The number after `+` must be higher than the one on Google Play. Google Play makes a small download for each phone from the bundle.

`website/download/YearDots.apk` is an old build. The website no longer links to it.
