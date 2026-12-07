// packages/crash_screen/test/golden/crash_screen_golden_test.dart

import 'package:crash_screen/crash_screen.dart' show CrashScreen;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  /// Tag that keeps these tests out of the coverage run.
  const golden = ['golden'];

  /// Fixed error text, so the image never depends on a runtime message.
  const error = 'StateError: golden crash';

  /// Fixed route; only its presence matters, it is never navigated to.
  const resumePath = '/home';

  /// Fixed trace text. A live [StackTrace.current] changes with every
  /// run and machine, which would break the comparison.
  final stackTrace = StackTrace.fromString(
    '#0      main (file:///golden/main.dart:1:1)\n'
    '#1      run (file:///golden/run.dart:2:2)',
  );

  testWidgets(
    'CrashScreen renders correctly',
    tags: golden,
    (tester) async {
      // Explicit surface size for consistent rendering across platforms.
      await tester.binding.setSurfaceSize(const Size(800, 600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: CrashScreen(
            error: error,
            stackTrace: stackTrace,
            resumePath: resumePath,
            onReport: () {},
          ),
        ),
      );

      await expectLater(
        find.byType(CrashScreen),
        matchesGoldenFile('goldens/crash_screen.png'),
      );
    },
  );
}
