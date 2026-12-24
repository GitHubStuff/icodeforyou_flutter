// packages/crash_screen/test/src/crash_screen_args_test.dart

import 'package:crash_screen/src/crash_screen_args.dart' show CrashScreenArgs;
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CrashScreenArgs', () {
    test('holds the values it is given', () {
      final error = StateError('boom');
      final stackTrace = StackTrace.current;
      var resumeCount = 0;

      final args = CrashScreenArgs(
        error: error,
        stackTrace: stackTrace,
        onResume: () => resumeCount++,
      );
      args.onResume?.call();

      expect(args.error, same(error));
      expect(args.stackTrace, same(stackTrace));
      expect(resumeCount, 1);
    });

    test('defaults stackTrace and onResume to null', () {
      final args = CrashScreenArgs(error: StateError('boom'));

      expect(args.stackTrace, isNull);
      expect(args.onResume, isNull);
    });
  });
}
