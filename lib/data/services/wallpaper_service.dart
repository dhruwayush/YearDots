import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Talks to the native Android live wallpaper.
class WallpaperService {
  static const _channel = MethodChannel('com.yeardots.year_dots/native');

  static Future<void> openLiveWallpaperPicker() async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod('openLiveWallpaperPicker');
    } on PlatformException catch (e) {
      debugPrint("Failed to open picker: ${e.message}");
    }
  }
}
