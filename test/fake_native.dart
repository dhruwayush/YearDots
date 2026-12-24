import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Stands in for MainActivity.kt. Methods not in [replies] return null.
void fakeNative([Map<String, Object?> replies = const {}]) {
  TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('com.yeardots.year_dots/native'),
        (call) async => replies[call.method],
      );
}
