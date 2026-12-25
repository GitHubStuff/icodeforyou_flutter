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

  // The band of each line, and the width of the circle at its narrowest edge.
  const bands =
      <({Key key, String name, double start, double end, double maxWidth})>[
        (key: topKey, name: 'topLine', start: 40, end: 60, maxWidth: 160),
        (
          key: middleKey,
          name: 'middleLine',
          start: 80,
          end: 120,
          maxWidth: 195.959,
        ),
        (
          key: bottomKey,
          name: 'bottomLine',
          start: 130,
          end: 150,
          maxWidth: 173.205,
        ),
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

  MessageBall ballWithBoxes(Size size) => MessageBall(
    topLine: SizedBox.fromSize(key: topKey, size: size),
    middleLine: SizedBox.fromSize(key: middleKey, size: size),
    bottomLine: SizedBox.fromSize(key: bottomKey, size: size),
    color: color,
    radius: radius,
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
      for (final band in bands) {
        final center = Offset(radius, (band.start + band.end) / 2);

        testWidgets(
          '${band.name} keeps its natural size, centered in its band',
          (tester) async {
            await pumpBall(tester, ballWithBoxes(const Size(30, 10)));

            final rect = lineRect(tester, band.key);

            expect(rect.width, moreOrLessEquals(30, epsilon: tolerance));
            expect(rect.height, moreOrLessEquals(10, epsilon: tolerance));
            expect(
              rect.center,
              within<Offset>(distance: tolerance, from: center),
            );
          },
        );

        testWidgets('${band.name} shrinks to the height of its band', (
          tester,
        ) async {
          await pumpBall(tester, ballWithBoxes(const Size.square(1000)));

          final rect = lineRect(tester, band.key);

          expect(rect.top, moreOrLessEquals(band.start, epsilon: tolerance));
          expect(rect.bottom, moreOrLessEquals(band.end, epsilon: tolerance));
          expect(
            rect.center,
            within<Offset>(distance: tolerance, from: center),
          );
        });

        testWidgets('${band.name} shrinks to the width of the circle', (
          tester,
        ) async {
          await pumpBall(tester, ballWithBoxes(const Size(1000, 10)));

          final rect = lineRect(tester, band.key);

          expect(
            rect.width,
            moreOrLessEquals(band.maxWidth, epsilon: tolerance),
          );
          expect(
            rect.center,
            within<Offset>(distance: tolerance, from: center),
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
