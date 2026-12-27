// packages/ping_pong_arena/test/src/exit/shrink_exit_test.dart

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ping_pong_arena/src/exit/exit_animation.dart'
    show ExitAnimation;
import 'package:ping_pong_arena/src/exit/shrink_exit.dart' show ShrinkExit;

void main() {
  const child = SizedBox.square(key: Key('child'), dimension: 40);

  Future<void> pumpExit(
    WidgetTester tester,
    ExitAnimation exit,
    Animation<double> progress,
  ) => tester.pumpWidget(
    Center(
      child: Builder(
        builder: (context) => exit.build(context, progress, child),
      ),
    ),
  );

  /// The child as it appears on screen, scale included.
  Rect childRect(WidgetTester tester) {
    final finder = find.byKey(const Key('child'));
    return Rect.fromPoints(
      tester.getTopLeft(finder),
      tester.getBottomRight(finder),
    );
  }

  group('ShrinkExit', () {
    test('takes 500 ms and eases in by default', () {
      const exit = ShrinkExit();

      expect(exit.duration, const Duration(milliseconds: 500));
      expect(exit.curve, Curves.easeIn);
    });

    test('keeps the duration and curve it is given', () {
      const exit = ShrinkExit(duration: Duration.zero, curve: Curves.linear);

      expect(exit.duration, Duration.zero);
      expect(exit.curve, Curves.linear);
    });

    testWidgets('shrinks about its center as progress runs', (tester) async {
      final progress = AnimationController(vsync: tester);
      addTearDown(progress.dispose);
      await pumpExit(tester, const ShrinkExit(curve: Curves.linear), progress);
      final whole = childRect(tester);
      expect(whole.width, 40);

      progress.value = 0.25;
      await tester.pump();
      expect(childRect(tester).width, closeTo(30, 1e-6));
      expect(childRect(tester).center, whole.center);

      progress.value = 1;
      await tester.pump();
      expect(childRect(tester).width, closeTo(0, 1e-6));
    });

    testWidgets('follows its curve', (tester) async {
      await pumpExit(
        tester,
        const ShrinkExit(),
        const AlwaysStoppedAnimation(0.5),
      );

      expect(
        childRect(tester).width,
        closeTo(40 * (1 - Curves.easeIn.transform(0.5)), 1e-6),
      );
    });
  });
}
