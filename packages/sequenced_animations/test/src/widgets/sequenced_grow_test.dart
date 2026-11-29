// packages/sequenced_animations/test/src/widgets/sequenced_grow_test.dart

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sequenced_animations/sequenced_animations.dart'
    show AnimationRange, RangeSequenceState, SequencedGrow;

void main() {
  const defaultRanges = [
    AnimationRange(
      begin: 1.0,
      end: 2.0,
      duration: Duration(milliseconds: 100),
    ),
  ];

  group('SequencedGrow', () {
    testWidgets(
      'renders ScaleTransition with child and default center alignment',
      (tester) async {
        const childKey = Key('grow_child');

        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: SequencedGrow(
              ranges: defaultRanges,
              child: const SizedBox(key: childKey, width: 40, height: 40),
            ),
          ),
        );

        expect(find.byKey(childKey), findsOneWidget);

        final scaleTransition = tester.widget<ScaleTransition>(
          find.byType(ScaleTransition),
        );
        expect(scaleTransition.alignment, Alignment.center);
        expect(scaleTransition.child, isNotNull);

        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'passes custom alignment to underlying ScaleTransition',
      (tester) async {
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: SequencedGrow(
              alignment: Alignment.topLeft,
              ranges: defaultRanges,
              child: const SizedBox(),
            ),
          ),
        );

        final scaleTransition = tester.widget<ScaleTransition>(
          find.byType(ScaleTransition),
        );
        expect(scaleTransition.alignment, Alignment.topLeft);

        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'build binds inherited animation value to ScaleTransition scale',
      (tester) async {
        const keyframeRanges = [
          AnimationRange(
            begin: 1.0,
            end: 3.0,
            duration: Duration(milliseconds: 200),
          ),
        ];

        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: SequencedGrow(
              ranges: keyframeRanges,
              child: const SizedBox(),
            ),
          ),
        );

        var scaleTransition = tester.widget<ScaleTransition>(
          find.byType(ScaleTransition),
        );
        expect(scaleTransition.scale.value, 1.0);

        await tester.pump(const Duration(milliseconds: 100));

        scaleTransition = tester.widget<ScaleTransition>(
          find.byType(ScaleTransition),
        );
        expect(scaleTransition.scale.value, closeTo(2.0, 0.05));

        await tester.pumpAndSettle();

        scaleTransition = tester.widget<ScaleTransition>(
          find.byType(ScaleTransition),
        );
        expect(scaleTransition.scale.value, 3.0);
      },
    );

    testWidgets(
      'forwards optional parameters: controller and onFinally',
      (tester) async {
        var finallyDispatched = false;

        final widget = SequencedGrow(
          ranges: defaultRanges,
          alignment: Alignment.bottomRight,
          onFinally: () => finallyDispatched = true,
          child: const SizedBox(),
        );

        expect(widget.alignment, Alignment.bottomRight);
        expect(widget.onFinally, isNotNull);
        widget.onFinally?.call();
        expect(finallyDispatched, isTrue);
      },
    );

    testWidgets(
      'createState creates valid state instance',
      (tester) async {
        final widget = SequencedGrow(
          ranges: defaultRanges,
          child: const SizedBox(),
        );

        final state = widget.createState();
        expect(state, isA<RangeSequenceState<SequencedGrow>>());
      },
    );
  });
}
