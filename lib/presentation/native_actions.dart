import 'package:flutter/material.dart';
import 'package:year_dots/data/services/native_service.dart';

Future<void> openWallpaperPicker(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  if (!await NativeService.openLiveWallpaperPicker()) {
    messenger.showSnackBar(const SnackBar(
      content: Text("Couldn't open the wallpaper picker. Look for YearDots under live wallpapers in your phone's settings."),
    ));
  }
}

Future<void> addHomeScreenWidget(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  if (!await NativeService.addWidget()) {
    messenger.showSnackBar(const SnackBar(
      content: Text('To add the widget, touch and hold your home screen, tap Widgets and choose YearDots.'),
    ));
  }
}
