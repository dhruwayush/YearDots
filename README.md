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
3. Build one APK per processor type:

   ```bash
   flutter build apk --release --split-per-abi
   ```

`app-arm64-v8a-release.apk` suits nearly all current phones and is much smaller than a combined APK. `app-armeabi-v7a-release.apk` is for old 32-bit phones.

Once you publish a split APK, keep publishing split ones. Flutter adds 2000 to the arm64 build number (1000 for 32-bit), so a later combined APK would count as a downgrade and Android would refuse to install it.
