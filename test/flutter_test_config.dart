import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads real fonts, because the default test font is far wider than any real
/// one and makes layouts overflow that fit on a phone.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final roboto = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  await _load('Roboto', ['$roboto/Roboto-Regular.ttf', '$roboto/Roboto-Medium.ttf', '$roboto/Roboto-Bold.ttf']);
  await _load('SpaceGrotesk', ['assets/fonts/SpaceGrotesk-SemiBold.ttf', 'assets/fonts/SpaceGrotesk-Bold.ttf']);
  await _load('SplineSans', [
    'assets/fonts/SplineSans-Regular.ttf',
    'assets/fonts/SplineSans-SemiBold.ttf',
    'assets/fonts/SplineSans-Bold.ttf',
  ]);
  await _load('Inter', ['assets/fonts/Inter-Regular.ttf']);
  await testMain();
}

Future<void> _load(String family, List<String> paths) {
  final loader = FontLoader(family);
  for (final path in paths) {
    loader.addFont(File(path).readAsBytes().then(ByteData.sublistView));
  }
  return loader.load();
}
