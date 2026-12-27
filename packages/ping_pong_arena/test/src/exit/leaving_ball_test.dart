// packages/ping_pong_arena/test/src/exit/leaving_ball_test.dart

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ping_pong_arena/src/exit/exit_animation.dart'
    show ExitAnimation;
import 'package:ping_pong_arena/src/exit/leaving_ball.dart' show LeavingBall;
import 'package:ping_pong_arena/src/exit/shrink_exit.dart' show ShrinkExit;

void main() {
  const half = Duration(milliseconds: 250);

  group('LeavingBall', () {
    late int gone;
    late int taps;

    setUp(() => gone = taps = 0);

    Future<void> show(
      WidgetTester tester, {
      ExitAnimation exit = const ShrinkExit(curve: Curves.linear),
      bool reducedMotion = false,
    }) => tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(disableAnimations: reducedMotion),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: LeavingBall(
              exit: exit,
              onGone: () => gone++,
              child: GestureDetector(
                onTap: () => taps++,
                child: const SizedBox.square(
                  dimension: 40,
                  child: Text('ball'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    double scale(WidgetTester tester) => tester
        .widget<ScaleTransition>(find.byType(ScaleTransition))
        .scale
        .value;

    testWidgets('plays the exit, then reports once', (tester) async {
      await show(tester);
      expect(scale(tester), 1);

      await tester.pump(half);
      expect(scale(tester), 0.5);
      expect(gone, 0);

      await tester.pump(half);
      await tester.pump(const Duration(milliseconds: 1));
      expect(scale(tester), 0);
      expect(gone, 1);

      await tester.pump(half);
      expect(gone, 1);
    });

    testWidgets('a duration of zero is gone at once', (tester) async {
      await show(tester, exit: const ShrinkExit(duration: Duration.zero));

      expect(scale(tester), 0);
      expect(gone, 1);
    });

    testWidgets('does not report an exit that is cut short', (tester) async {
      await show(tester);
      await tester.pump(half);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(half * 2);

      expect(gone, 0);
    });

    testWidgets('keeps the exit it started with', (tester) async {
      await show(tester);
      await tester.pump(half);
      await show(tester, exit: const ShrinkExit(duration: Duration.zero));
      expect(scale(tester), 0.5);
      expect(gone, 0);
    });

    testWidgets('ignores taps', (tester) async {
      await show(tester);
      await tester.tapAt(tester.getCenter(find.byType(LeavingBall)));

      expect(taps, 0);
    });

    testWidgets('is hidden from screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await show(tester);

      expect(find.bySemanticsLabel('ball'), findsNothing);
      handle.dispose();
    });

    testWidgets('takes its full time under reduced motion', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await show(tester, reducedMotion: true);
      await tester.pump(half);

      expect(scale(tester), 0.5);
      expect(gone, 0);
    });
  });
}
