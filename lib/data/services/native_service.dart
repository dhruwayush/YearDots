import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Calls into MainActivity.kt.
class NativeService {
  static const _channel = MethodChannel('com.yeardots.year_dots/native');

  /// False if this phone can't open a wallpaper picker.
  static Future<bool> openLiveWallpaperPicker() async =>
      await _invoke<bool>('openLiveWallpaperPicker') ?? false;

  /// False if this phone's home screen can't add widgets from an app.
  static Future<bool> addWidget() async => await _invoke<bool>('addWidget') ?? false;

  /// Redraws home screen widgets with the saved settings.
  static Future<void> refreshWidgets() => _invoke<void>('refreshWidgets');

  /// The month names the wallpaper uses, in the phone's language.
  static Future<List<String>?> monthNames() async =>
      (await _invoke<List<Object?>>('monthNames'))?.cast<String>();

  static Future<T?> _invoke<T>(String method) async {
    try {
      return await _channel.invokeMethod<T>(method);
    } on PlatformException catch (e) {
      debugPrint('$method failed: ${e.message}');
    } on MissingPluginException {
      debugPrint('$method is only available on Android');
    }
    return null;
  }
}
