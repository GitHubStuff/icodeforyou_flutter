// packages/ping_pong_arena/test/src/exit/fade_exit_test.dart

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ping_pong_arena/src/exit/fade_exit.dart' show FadeExit;

void main() {
  group('FadeExit', () {
    test('is quick', () {
      expect(const FadeExit().duration, const Duration(milliseconds: 150));
    });

    testWidgets('fades the ball without moving it', (tester) async {
      final progress = AnimationController(vsync: tester);
      addTearDown(progress.dispose);
      await tester.pumpWidget(
        Center(
          child: Builder(
            builder: (context) => const FadeExit().build(
              context,
              progress,
              const SizedBox.square(key: Key('child'), dimension: 40),
            ),
          ),
        ),
      );
      double opacity() => tester
          .widget<FadeTransition>(find.byType(FadeTransition))
          .opacity
          .value;
      final whole = tester.getRect(find.byKey(const Key('child')));
      expect(opacity(), 1);

      progress.value = 0.25;
      await tester.pump();
      expect(opacity(), 0.75);

      progress.value = 1;
      await tester.pump();
      expect(opacity(), 0);
      expect(tester.getRect(find.byKey(const Key('child'))), whole);
    });
  });
}
