import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:year_dots/core/constants/app_info.dart';

void main() {
  test('version shown in Settings matches pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(r'^version: ([\d.]+)', multiLine: true).firstMatch(pubspec)![1];
    expect(appVersion, version);
  });
}
