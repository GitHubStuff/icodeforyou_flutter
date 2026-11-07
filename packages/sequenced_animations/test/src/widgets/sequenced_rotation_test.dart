// packages/sequenced_animations/test/src/widgets/sequenced_rotation_test.dart

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sequenced_animations/src/core/animation_range.dart';
import 'package:sequenced_animations/src/core/range_sequence_widget.dart';
import 'package:sequenced_animations/src/widgets/sequenced_rotation.dart';

const _oneHundredMs = Duration(milliseconds: 100);
const _ranges = [AnimationRange(begin: 0, end: 0.5, duration: _oneHundredMs)];

RotationTransition _transition(WidgetTester tester) =>
    tester.widget<RotationTransition>(find.byType(RotationTransition));

void main() {
  group('SequencedRotation', () {
    testWidgets('is a RangeSequenceWidget', (tester) async {
      await tester.pumpWidget(
        SequencedRotation(ranges: _ranges, child: const SizedBox()),
      );

      expect(
        tester.widget(find.byType(SequencedRotation)),
        isA<RangeSequenceWidget>(),
      );
      expect(
        tester.state(find.byType(SequencedRotation)),
        isA<RangeSequenceState<SequencedRotation>>(),
      );
    });

    testWidgets('renders child inside a RotationTransition', (tester) async {
      const childKey = Key('child');

      await tester.pumpWidget(
        SequencedRotation(
          ranges: _ranges,
          child: const SizedBox(key: childKey),
        ),
      );

      expect(
        find.descendant(
          of: find.byType(RotationTransition),
          matching: find.byKey(childKey),
        ),
        findsOneWidget,
      );
    });

    testWidgets('defaults alignment to center', (tester) async {
      await tester.pumpWidget(
        SequencedRotation(ranges: _ranges, child: const SizedBox()),
      );

      expect(_transition(tester).alignment, Alignment.center);
    });

    testWidgets('passes a custom alignment to the RotationTransition', (
      tester,
    ) async {
      await tester.pumpWidget(
        SequencedRotation(
          ranges: _ranges,
          alignment: Alignment.bottomRight,
          child: const SizedBox(),
        ),
      );

      expect(_transition(tester).alignment, Alignment.bottomRight);
    });

    testWidgets('drives turns from ranges[0].begin to ranges[n].end', (
      tester,
    ) async {
      await tester.pumpWidget(
        SequencedRotation(ranges: _ranges, child: const SizedBox()),
      );

      expect(_transition(tester).turns.value, 0);

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(_transition(tester).turns.value, moreOrLessEquals(0.25));

      await tester.pump(const Duration(milliseconds: 50));
      expect(_transition(tester).turns.value, 0.5);
    });

    testWidgets('forwards key, controller and onFinally', (tester) async {
      const key = Key('rotation');
      final controller = AnimationController(
        vsync: const TestVSync(),
        duration: _oneHundredMs,
      );
      addTearDown(controller.dispose);
      var calls = 0;

      await tester.pumpWidget(
        SequencedRotation(
          key: key,
          controller: controller,
          ranges: _ranges,
          onFinally: () => calls++,
          child: const SizedBox(),
        ),
      );

      expect(find.byKey(key), findsOneWidget);

      controller.value = 1;
      await tester.pump();

      expect(_transition(tester).turns.value, 0.5);
      expect(calls, 1);
    });
  });
}
