// packages/sequenced_animations/test/src/widgets/sequenced_opacity_test.dart

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sequenced_animations/src/core/animation_range.dart';
import 'package:sequenced_animations/src/core/range_sequence_widget.dart';
import 'package:sequenced_animations/src/widgets/sequenced_opacity.dart';

const _oneHundredMs = Duration(milliseconds: 100);
const _ranges = [AnimationRange(begin: 0, end: 1, duration: _oneHundredMs)];

FadeTransition _transition(WidgetTester tester) =>
    tester.widget<FadeTransition>(find.byType(FadeTransition));

void main() {
  group('SequencedOpacity', () {
    testWidgets('is a RangeSequenceWidget', (tester) async {
      await tester.pumpWidget(
        SequencedOpacity(ranges: _ranges, child: const SizedBox()),
      );

      expect(
        tester.widget(find.byType(SequencedOpacity)),
        isA<RangeSequenceWidget>(),
      );
      expect(
        tester.state(find.byType(SequencedOpacity)),
        isA<RangeSequenceState<SequencedOpacity>>(),
      );
    });

    testWidgets('renders child inside a FadeTransition', (tester) async {
      const childKey = Key('child');

      await tester.pumpWidget(
        SequencedOpacity(
          ranges: _ranges,
          child: const SizedBox(key: childKey),
        ),
      );

      expect(
        find.descendant(
          of: find.byType(FadeTransition),
          matching: find.byKey(childKey),
        ),
        findsOneWidget,
      );
    });

    testWidgets('drives opacity from ranges[0].begin to ranges[n].end', (
      tester,
    ) async {
      await tester.pumpWidget(
        SequencedOpacity(ranges: _ranges, child: const SizedBox()),
      );

      expect(_transition(tester).opacity.value, 0);

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(_transition(tester).opacity.value, moreOrLessEquals(0.5));

      await tester.pump(const Duration(milliseconds: 50));
      expect(_transition(tester).opacity.value, 1);
    });

    testWidgets('forwards key, controller and onFinally', (tester) async {
      const key = Key('opacity');
      final controller = AnimationController(
        vsync: const TestVSync(),
        duration: _oneHundredMs,
      );
      addTearDown(controller.dispose);
      var calls = 0;

      await tester.pumpWidget(
        SequencedOpacity(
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

      expect(_transition(tester).opacity.value, 1);
      expect(calls, 1);
    });
  });
}
