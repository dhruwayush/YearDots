# YearDots

An Android live wallpaper that shows the year as a grid of dots, one per day.

## How it works

- `android/app/src/main/kotlin/com/yeardots/year_dots/YearDotsWallpaperService.kt` draws the wallpaper.
- `lib/` is the Flutter app: a preview, the customizer and settings. It saves the theme to shared preferences, which the wallpaper service reads.
- `lib/presentation/painters/wallpaper_painter.dart` draws the in-app preview. It mirrors the Kotlin drawing code, so change both together.
- `website/` is the static site, including the APK people download.

## Develop

```bash
flutter pub get
flutter analyze
flutter test
```

## Release

1. Raise `version` in `pubspec.yaml` and `appVersion` in `lib/core/constants/app_info.dart`. The number after `+` must go up every release.
2. Put your signing details in `android/key.properties` (never commit it).
3. Build one APK per processor type:

   ```bash
   flutter build apk --release --split-per-abi
   ```

`app-arm64-v8a-release.apk` suits nearly all current phones and is much smaller than a combined APK. `app-armeabi-v7a-release.apk` is for old 32-bit phones.
