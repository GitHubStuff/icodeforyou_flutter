// packages/message_ball/test/src/message_ball_test.dart
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haptic_intensity/haptic_intensity.dart' show HapticIntensity;
import 'package:message_ball/message_ball.dart' show MessageBall;

void main() {
  const radius = 100.0;
  const diameter = radius * 2;
  const color = Color(0xFF3F51B5);
  const tolerance = 0.01;

  const topKey = Key('top');
  const middleKey = Key('middle');
  const bottomKey = Key('bottom');

  const gap = 8.0;

  // The largest size of each line in a ball with a radius of 100.
  const limits = <({Key key, String name, double height, double width})>[
    (key: topKey, name: 'topLine', height: 37.439, width: 141.421),
    (key: middleKey, name: 'middleLine', height: 50.543, width: 193.508),
    (key: bottomKey, name: 'bottomLine', height: 37.439, width: 141.421),
  ];

  final ball = find.byType(MessageBall);

  // Haptics and taps, in the order they happen.
  final events = <String>[];

  setUp(() {
    events.clear();
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'HapticFeedback.vibrate') events.add('haptic');
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  void recordTap() => events.add('tap');

  Future<void> pumpBall(WidgetTester tester, MessageBall messageBall) =>
      tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(child: messageBall),
        ),
      );

  MessageBall ballWithSizes({
    required Size top,
    required Size middle,
    required Size bottom,
    double ballRadius = radius,
  }) => MessageBall(
    topLine: SizedBox.fromSize(key: topKey, size: top),
    middleLine: SizedBox.fromSize(key: middleKey, size: middle),
    bottomLine: SizedBox.fromSize(key: bottomKey, size: bottom),
    color: color,
    radius: ballRadius,
  );

  MessageBall ballWithBoxes(Size size, {double ballRadius = radius}) =>
      ballWithSizes(
        top: size,
        middle: size,
        bottom: size,
        ballRadius: ballRadius,
      );

  MessageBall ballWithText({VoidCallback? onTap, HapticIntensity? haptic}) =>
      haptic == null
      ? MessageBall(
          topLine: const Text('one'),
          middleLine: const Text('two'),
          bottomLine: const Text('three'),
          color: color,
          radius: radius,
          onTap: onTap,
        )
      : MessageBall(
          topLine: const Text('one'),
          middleLine: const Text('two'),
          bottomLine: const Text('three'),
          color: color,
          radius: radius,
          haptic: haptic,
          onTap: onTap,
        );

  // The bounds of a line, relative to the top left corner of the ball.
  Rect lineRect(WidgetTester tester, Key key) =>
      tester.getRect(find.byKey(key)).shift(-tester.getTopLeft(ball));

  // Checks that the middle line is centered in a ball of [ballRadius], with
  // the other two lines centered above and below it at the fixed gap.
  void expectSpacing(WidgetTester tester, {double ballRadius = radius}) {
    final top = lineRect(tester, topKey);
    final middle = lineRect(tester, middleKey);
    final bottom = lineRect(tester, bottomKey);

    expect(
      middle.center,
      within<Offset>(distance: tolerance, from: Offset(ballRadius, ballRadius)),
    );
    expect(top.center.dx, moreOrLessEquals(ballRadius, epsilon: tolerance));
    expect(bottom.center.dx, moreOrLessEquals(ballRadius, epsilon: tolerance));
    expect(middle.top - top.bottom, moreOrLessEquals(gap, epsilon: tolerance));
    expect(
      bottom.top - middle.bottom,
      moreOrLessEquals(gap, epsilon: tolerance),
    );
  }

  group('MessageBall', () {
    group('radius', () {
      testWidgets('sets the size of the ball', (tester) async {
        await pumpBall(tester, ballWithText());

        expect(tester.getSize(ball), const Size.square(diameter));
      });

      for (final invalid in [0.0, -1.0]) {
        test('of $invalid is rejected', () {
          expect(
            () => MessageBall(
              topLine: const SizedBox(),
              middleLine: const SizedBox(),
              bottomLine: const SizedBox(),
              color: color,
              radius: invalid,
            ),
            throwsAssertionError,
          );
        });
      }
    });

    testWidgets('fills a circle with color', (tester) async {
      await pumpBall(tester, ballWithText());

      final box = tester.widget<DecoratedBox>(
        find.descendant(of: ball, matching: find.byType(DecoratedBox)),
      );

      expect(
        box.decoration,
        const BoxDecoration(color: color, shape: BoxShape.circle),
      );
    });

    group('layout', () {
      for (final (name, size) in const [
        ('small', Size(30, 10)),
        ('tall', Size(10, 1000)),
        ('wide', Size(1000, 10)),
        ('large', Size.square(1000)),
      ]) {
        testWidgets('keeps 8 pixels around a $name middle line', (
          tester,
        ) async {
          await pumpBall(tester, ballWithBoxes(size));

          expectSpacing(tester);
        });

        testWidgets('keeps $name lines inside the circle', (tester) async {
          await pumpBall(tester, ballWithBoxes(size));

          for (final limit in limits) {
            final rect = lineRect(tester, limit.key);

            for (final corner in [
              rect.topLeft,
              rect.topRight,
              rect.bottomLeft,
              rect.bottomRight,
            ]) {
              expect(
                (corner - const Offset(radius, radius)).distance,
                lessThanOrEqualTo(radius + tolerance),
              );
            }
          }
        });
      }

      testWidgets('centers the middle line between lines of unequal height', (
        tester,
      ) async {
        await pumpBall(
          tester,
          ballWithSizes(
            top: const Size(30, 30),
            middle: const Size(30, 20),
            bottom: const Size(30, 5),
          ),
        );

        expectSpacing(tester);
      });

      testWidgets('follows a new radius', (tester) async {
        await pumpBall(tester, ballWithBoxes(const Size.square(1000)));
        await pumpBall(
          tester,
          ballWithBoxes(const Size.square(1000), ballRadius: 50),
        );

        expectSpacing(tester, ballRadius: 50);
      });

      testWidgets('drops the lines when the gaps leave no room', (
        tester,
      ) async {
        await pumpBall(
          tester,
          ballWithBoxes(const Size.square(10), ballRadius: 5),
        );

        final lines = tester.renderObjectList<RenderBox>(
          find.descendant(of: ball, matching: find.byType(FittedBox)),
        );

        expect(lines.map((line) => line.size), everyElement(Size.zero));
      });

      for (final limit in limits) {
        testWidgets('${limit.name} keeps its natural size', (tester) async {
          await pumpBall(tester, ballWithBoxes(const Size(30, 10)));

          final rect = lineRect(tester, limit.key);

          expect(rect.width, moreOrLessEquals(30, epsilon: tolerance));
          expect(rect.height, moreOrLessEquals(10, epsilon: tolerance));
        });

        testWidgets('${limit.name} shrinks to its largest height', (
          tester,
        ) async {
          await pumpBall(tester, ballWithBoxes(const Size.square(1000)));

          expect(
            lineRect(tester, limit.key).height,
            moreOrLessEquals(limit.height, epsilon: tolerance),
          );
        });

        testWidgets('${limit.name} shrinks to the width of the circle', (
          tester,
        ) async {
          await pumpBall(tester, ballWithBoxes(const Size(1000, 10)));

          expect(
            lineRect(tester, limit.key).width,
            moreOrLessEquals(limit.width, epsilon: tolerance),
          );
        });
      }
    });

    group('tapping', () {
      testWidgets('calls onTap once', (tester) async {
        await pumpBall(tester, ballWithText(onTap: recordTap));

        await tester.tap(ball);

        expect(events, ['tap']);
      });

      testWidgets('on a line calls onTap', (tester) async {
        await pumpBall(tester, ballWithText(onTap: recordTap));

        await tester.tap(find.text('one'));

        expect(events, ['tap']);
      });

      testWidgets('just inside the edge calls onTap', (tester) async {
        await pumpBall(tester, ballWithText(onTap: recordTap));

        await tester.tapAt(
          tester.getCenter(ball) - const Offset(radius - 2, 0),
        );

        expect(events, ['tap']);
      });

      testWidgets('in the corners outside the circle does nothing', (
        tester,
      ) async {
        await pumpBall(
          tester,
          ballWithText(onTap: recordTap, haptic: HapticIntensity.light),
        );

        final corners = tester.getRect(ball).deflate(5);
        await tester.tapAt(corners.topLeft);
        await tester.tapAt(corners.topRight);
        await tester.tapAt(corners.bottomLeft);
        await tester.tapAt(corners.bottomRight);

        expect(events, isEmpty);
      });

      testWidgets('fires the haptic before onTap', (tester) async {
        await pumpBall(
          tester,
          ballWithText(onTap: recordTap, haptic: HapticIntensity.light),
        );

        await tester.tap(ball);

        expect(events, ['haptic', 'tap']);
      });

      testWidgets('gives no haptic when onTap is null', (tester) async {
        await pumpBall(tester, ballWithText(haptic: HapticIntensity.light));

        await tester.tap(ball);

        expect(events, isEmpty);
      });
    });

    test('haptic defaults to none', () {
      expect(ballWithText().haptic, HapticIntensity.none);
    });

    group('semantics', () {
      testWidgets('is a tappable button when onTap is set', (tester) async {
        await pumpBall(tester, ballWithText(onTap: recordTap));

        final data = tester.getSemantics(ball).getSemanticsData();

        expect(data.label, 'one\ntwo\nthree');
        expect(data.flagsCollection.isButton, isTrue);
        expect(data.hasAction(SemanticsAction.tap), isTrue);
      });

      testWidgets('is not a button when onTap is null', (tester) async {
        await pumpBall(tester, ballWithText());

        final data = tester.getSemantics(ball).getSemanticsData();

        expect(data.label, 'one\ntwo\nthree');
        expect(data.flagsCollection.isButton, isFalse);
        expect(data.hasAction(SemanticsAction.tap), isFalse);
      });
    });
  });
}
