// packages/ping_pong_arena/test/src/balls/ping_pong_ball_test.dart

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/semantics.dart' show SemanticsAction, SemanticsData;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haptic_intensity/haptic_intensity.dart' show HapticIntensity;
import 'package:ping_pong_arena/src/balls/haptics_switch.dart'
    show HapticsSwitch;
import 'package:ping_pong_arena/src/balls/ping_pong_ball.dart';
import 'package:ping_pong_arena/src/exit/shrink_exit.dart' show ShrinkExit;
import 'package:ping_pong_arena/src/sounds/arena_sound.dart' show ArenaSound;

void main() {
  const border = Color(0xFF123456);
  const fill = Color(0xFF654321);
  const child = SizedBox(key: Key('child'));

  Widget wrap(Widget widget) => Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: widget),
  );

  group('PingPongBall', () {
    test('exposes its fields', () {
      void onTap() {}
      final ball = PingPongBall(
        id: 1,
        color: fill,
        radius: 12,
        border: border,
        speed: 80,
        onTap: onTap,
        child: child,
      );

      expect(ball.radius, 12);
      expect(ball.id, 1);
      expect(ball.border, border);
      expect(ball.color, fill);
      expect(ball.speed, 80);
      expect(ball.onTap, same(onTap));
      expect(ball.child, same(child));
    });

    test('haptic defaults to none', () {
      const ball = PingPongBall(
        id: 1,
        radius: 12,
        border: border,
        color: fill,
        child: child,
      );

      expect(ball.haptic, HapticIntensity.none);
    });

    test('defaults speed and onTap to null', () {
      const ball = PingPongBall(
        id: 1,
        color: fill,
        radius: 12,
        border: border,
        child: child,
      );

      expect(ball.speed, isNull);
      expect(ball.onTap, isNull);
    });

    test('exposes its collision limit, which defaults to none', () {
      PingPongBall ball({int? collisionLimit}) => PingPongBall(
        id: 1,
        radius: 12,
        border: border,
        color: fill,
        collisionLimit: collisionLimit,
        child: child,
      );

      expect(ball().collisionLimit, isNull);
      expect(ball(collisionLimit: 1).collisionLimit, 1);
      expect(ball(collisionLimit: 20).collisionLimit, 20);
      expect(() => ball(collisionLimit: 0), throwsAssertionError);
      expect(() => ball(collisionLimit: -1), throwsAssertionError);
    });

    test('exposes its exit animation, which defaults to none', () {
      const exit = ShrinkExit();
      PingPongBall ball({ShrinkExit? exitAnimation}) => PingPongBall(
        id: 1,
        radius: 12,
        border: border,
        color: fill,
        exitAnimation: exitAnimation,
        child: child,
      );

      expect(ball().exitAnimation, isNull);
      expect(ball(exitAnimation: exit).exitAnimation, same(exit));
    });

    test('exposes its exit sound, which defaults to none', () {
      const pop = _SilentSound();
      PingPongBall ball({ArenaSound? exitSound}) => PingPongBall(
        id: 1,
        radius: 12,
        border: border,
        color: fill,
        exitSound: exitSound,
        child: child,
      );

      expect(ball().exitSound, isNull);
      expect(ball(exitSound: pop).exitSound, same(pop));
    });

    test('diameter is twice the radius', () {
      const ball = PingPongBall(
        id: 1,
        color: fill,
        radius: 12,
        border: border,
        child: child,
      );

      expect(ball.diameter, 24);
    });

    test('border width is two logical pixels', () {
      expect(PingPongBall.borderWidth, 2);
    });

    test('rejects a non-positive radius', () {
      expect(
        () => PingPongBall(
          id: 1,
          color: fill,
          radius: 0,
          border: border,
          child: child,
        ),
        throwsAssertionError,
      );
    });

    test('rejects a negative speed', () {
      expect(
        () => PingPongBall(
          id: 1,
          color: fill,
          radius: 12,
          border: border,
          speed: -1,
          child: child,
        ),
        throwsAssertionError,
      );
    });

    testWidgets('lays out as a square of its diameter', (tester) async {
      await tester.pumpWidget(
        wrap(
          const PingPongBall(
            id: 1,
            color: fill,
            radius: 12,
            border: border,
            child: child,
          ),
        ),
      );

      expect(tester.getSize(find.byType(PingPongBall)), const Size(24, 24));
    });

    testWidgets('clips its child to an oval', (tester) async {
      await tester.pumpWidget(
        wrap(
          const PingPongBall(
            id: 1,
            color: fill,
            radius: 12,
            border: border,
            child: child,
          ),
        ),
      );

      expect(
        find.ancestor(
          of: find.byKey(const Key('child')),
          matching: find.byType(ClipOval),
        ),
        findsOneWidget,
      );
    });

    testWidgets('draws a circular foreground border', (tester) async {
      await tester.pumpWidget(
        wrap(
          const PingPongBall(
            id: 1,
            color: fill,
            radius: 12,
            border: border,
            child: child,
          ),
        ),
      );

      final box = tester.widget<DecoratedBox>(find.byType(DecoratedBox));
      final decoration = box.decoration as BoxDecoration;
      final side = decoration.border! as Border;

      expect(box.position, DecorationPosition.foreground);
      expect(decoration.shape, BoxShape.circle);
      expect(side.top.color, border);
      expect(side.top.width, PingPongBall.borderWidth);
      expect(side.isUniform, isTrue);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        wrap(
          PingPongBall(
            id: 1,
            color: fill,
            radius: 12,
            border: border,
            onTap: () => taps++,
            child: child,
          ),
        ),
      );

      await tester.tap(find.byType(PingPongBall));

      expect(taps, 1);
    });

    testWidgets('is passive without onTap', (tester) async {
      await tester.pumpWidget(
        wrap(
          const PingPongBall(
            id: 1,
            color: fill,
            radius: 12,
            border: border,
            child: child,
          ),
        ),
      );

      await tester.tap(find.byType(PingPongBall), warnIfMissed: false);

      expect(tester.takeException(), isNull);
    });

    testWidgets('fills the circle behind its child', (tester) async {
      await tester.pumpWidget(
        wrap(
          const RepaintBoundary(
            child: PingPongBall(
              id: 1,
              radius: 12,
              border: border,
              color: fill,
              child: child,
            ),
          ),
        ),
      );

      // Painted pixels: the fill in the middle, nothing in the corner.
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find
            .ancestor(
              of: find.byType(PingPongBall),
              matching: find.byType(RepaintBoundary),
            )
            .first,
      );
      final pixels = await tester.runAsync(() async {
        final image = await boundary.toImage();
        final data = await image.toByteData();
        image.dispose();
        return data!;
      });

      expect(pixels!.getUint32((12 * 24 + 12) * 4), 0x654321FF);
      expect(pixels.getUint32(0), 0);
    });

    testWidgets('ignores taps in the corners outside the circle', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        wrap(
          PingPongBall(
            id: 1,
            radius: 40,
            border: border,
            color: fill,
            onTap: () => taps++,
            child: child,
          ),
        ),
      );

      final corners = tester.getRect(find.byType(PingPongBall)).deflate(2);
      await tester.tapAt(corners.topLeft);
      await tester.tapAt(corners.topRight);
      await tester.tapAt(corners.bottomLeft);
      await tester.tapAt(corners.bottomRight);
      expect(taps, 0);

      await tester.tapAt(corners.centerLeft);
      expect(taps, 1);
    });

    group('haptic', () {
      late List<String> events;

      setUp(() => events = []);

      Future<void> pumpAndTap(
        WidgetTester tester, {
        required HapticIntensity haptic,
        VoidCallback? onTap,
        bool hapticsOn = true,
      }) async {
        final messenger = tester.binding.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(SystemChannels.platform, (
          call,
        ) async {
          if (call.method == 'HapticFeedback.vibrate') events.add('haptic');
          return null;
        });
        addTearDown(
          () =>
              messenger.setMockMethodCallHandler(SystemChannels.platform, null),
        );
        await tester.pumpWidget(
          HapticsSwitch(
            isOn: hapticsOn,
            child: wrap(
              PingPongBall(
                id: 1,
                radius: 12,
                border: border,
                color: fill,
                haptic: haptic,
                onTap: onTap,
                child: child,
              ),
            ),
          ),
        );
        await tester.tap(find.byType(PingPongBall), warnIfMissed: false);
      }

      testWidgets('fires once, before onTap', (tester) async {
        await pumpAndTap(
          tester,
          haptic: HapticIntensity.light,
          onTap: () => events.add('tap'),
        );

        expect(events, ['haptic', 'tap']);
      });

      testWidgets('stays silent when haptics are off', (tester) async {
        await pumpAndTap(
          tester,
          haptic: HapticIntensity.light,
          onTap: () => events.add('tap'),
          hapticsOn: false,
        );

        expect(events, ['tap']);
      });

      testWidgets('none leaves only the tap', (tester) async {
        await pumpAndTap(
          tester,
          haptic: HapticIntensity.none,
          onTap: () => events.add('tap'),
        );

        expect(events, ['tap']);
      });

      testWidgets('never fires on a passive ball', (tester) async {
        await pumpAndTap(tester, haptic: HapticIntensity.light);

        expect(events, isEmpty);
      });
    });

    group('semantics', () {
      Future<SemanticsData> pumpSemantics(
        WidgetTester tester, {
        VoidCallback? onTap,
      }) async {
        await tester.pumpWidget(
          wrap(
            PingPongBall(
              id: 1,
              radius: 40,
              border: border,
              color: fill,
              onTap: onTap,
              child: const Text('hi'),
            ),
          ),
        );
        return tester
            .getSemantics(find.byType(PingPongBall))
            .getSemanticsData();
      }

      testWidgets('is a labelled, tappable button with onTap', (tester) async {
        final data = await pumpSemantics(tester, onTap: () {});

        expect(data.label, 'hi');
        expect(data.flagsCollection.isButton, isTrue);
        expect(data.hasAction(SemanticsAction.tap), isTrue);
      });

      testWidgets('is not a button without onTap', (tester) async {
        final data = await pumpSemantics(tester);

        expect(data.label, 'hi');
        expect(data.flagsCollection.isButton, isFalse);
        expect(data.hasAction(SemanticsAction.tap), isFalse);
      });
    });
  });
}

class _SilentSound implements ArenaSound {
  const _SilentSound();

  @override
  void play() {}
}
