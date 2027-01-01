// packages/spinning_widget/test/src/spinning_widget_test.dart

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sequenced_animations/sequenced_animations.dart'
    show
        AnimationRange,
        RangeSequenceWidget,
        SequencedGrow,
        SequencedOpacity,
        SequencedRotation;
import 'package:spinning_widget/spinning_widget.dart' show SpinningWidget;

const _logo = SizedBox.square(key: ValueKey('logo'), dimension: 100);

void main() {
  late int completions;

  setUp(() => completions = 0);

  Future<void> show(
    WidgetTester tester,
    Duration duration, {
    bool disableAnimations = false,
  }) {
    return tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(disableAnimations: disableAnimations),
        child: Center(
          child: SpinningWidget(
            duration: duration,
            onCompleted: () => completions++,
            child: _logo,
          ),
        ),
      ),
    );
  }

  List<List<AnimationRange>> ranges(WidgetTester tester) => [
    tester.widget<SequencedOpacity>(find.byType(SequencedOpacity)).ranges,
    tester.widget<SequencedRotation>(find.byType(SequencedRotation)).ranges,
    tester.widget<SequencedGrow>(find.byType(SequencedGrow)).ranges,
  ];

  group('SpinningWidget', () {
    for (final duration in const [
      Duration(milliseconds: 700),
      Duration(milliseconds: 2500),
      Duration(seconds: 3),
    ]) {
      testWidgets('runs for $duration, then stops and calls back once', (
        tester,
      ) async {
        await show(tester, duration);

        await tester.pump(duration - const Duration(milliseconds: 1));
        expect(tester.hasRunningAnimations, isTrue);
        expect(completions, 0);

        await tester.pump(const Duration(milliseconds: 2));
        expect(tester.hasRunningAnimations, isFalse);
        expect(completions, 1);

        await tester.pump(duration);
        expect(completions, 1);
      });

      testWidgets('every effect lasts exactly $duration', (tester) async {
        await show(tester, duration);

        for (final effect in ranges(tester)) {
          expect(RangeSequenceWidget.totalDuration(effect), duration);
        }
      });
    }

    testWidgets('ends with the child upright, at its own size', (tester) async {
      await show(tester, const Duration(seconds: 1));
      await tester.pumpAndSettle();

      final logo = find.byKey(const ValueKey('logo'));
      final topLeft = tester.getTopLeft(logo);
      final bottomRight = tester.getBottomRight(logo);
      expect(bottomRight.dx - topLeft.dx, closeTo(100, 0.01));
      expect(bottomRight.dy - topLeft.dy, closeTo(100, 0.01));
      expect(ranges(tester).map((effect) => effect.last.end), [1, 1, 1]);
    });

    testWidgets('does not replay when rebuilt with the same duration', (
      tester,
    ) async {
      await show(tester, const Duration(seconds: 1));
      await tester.pumpAndSettle();

      await show(tester, const Duration(seconds: 1));

      expect(tester.hasRunningAnimations, isFalse);
      expect(completions, 1);
    });

    testWidgets('replays and calls back again for a new duration', (
      tester,
    ) async {
      await show(tester, const Duration(seconds: 1));
      await tester.pumpAndSettle();

      await show(tester, const Duration(seconds: 2));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpAndSettle();

      expect(completions, 2);
    });

    testWidgets('never calls back when removed early', (tester) async {
      await show(tester, const Duration(seconds: 1));
      await tester.pump(const Duration(milliseconds: 300));

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));

      expect(completions, 0);
    });

    testWidgets('works without a callback', (tester) async {
      await tester.pumpWidget(
        const Center(
          child: SpinningWidget(duration: Duration(seconds: 1), child: _logo),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('reduced motion shows a still child and calls back on time', (
      tester,
    ) async {
      await show(tester, const Duration(seconds: 1), disableAnimations: true);
      expect(find.byType(SequencedRotation), findsNothing);
      expect(find.byKey(const ValueKey('logo')), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 999));
      expect(completions, 0);
      await tester.pump(const Duration(milliseconds: 2));
      expect(completions, 1);
    });

    for (final duration in const [Duration.zero, Duration(seconds: -1)]) {
      testWidgets('rejects a duration of $duration', (tester) async {
        await show(tester, duration);

        expect(
          tester.takeException(),
          isA<ArgumentError>().having(
            (error) => error.name,
            'name',
            'duration',
          ),
        );
      });
    }
  });
}
