// packages/crash_screen/test/src/crash_screen_test.dart

import 'package:flutter_test/flutter_test.dart';

import '../../lib/src/crash_screen_args.dart' show CrashScreenArgs;

void main() {
  group('CrashScreenArgs', () {
    test('holds the required error and defaults optionals to null', () {
      const args = CrashScreenArgs(error: 'boom');

      expect(args.error, 'boom');
      expect(args.stackTrace, isNull);
      expect(args.resumePath, isNull);
    });

    test('holds all supplied values', () {
      final trace = StackTrace.fromString('trace-line');
      final args = CrashScreenArgs(
        error: 'boom',
        stackTrace: trace,
        resumePath: '/home',
      );

      expect(args.error, 'boom');
      expect(args.stackTrace, same(trace));
      expect(args.resumePath, '/home');
    });
  });
}
