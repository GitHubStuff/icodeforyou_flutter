// packages/sequenced_animations/test/src/core/range_sequence_widget_test.dart

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sequenced_animations/sequenced_animations.dart';

class _TestRangeSequenceWidget extends RangeSequenceWidget {
  const _TestRangeSequenceWidget({
    required super.child,
    required super.ranges,
    super.onFinally,
    super.controller,
  });

  @override
  State<_TestRangeSequenceWidget> createState() =>
      _TestRangeSequenceWidgetState();
}

class _TestRangeSequenceWidgetState
    extends RangeSequenceState<_TestRangeSequenceWidget> {
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) => SizedBox(
        key: const ValueKey('animated_box'),
        height: animation.value,
        child: child,
      ),
      child: widget.child,
    );
  }
}

class _ExternalControllerHarness extends StatefulWidget {
  const _ExternalControllerHarness({
    required this.ranges,
    required this.onControllerCreated,
    this.onEnd,
    this.onFinally,
  });

  final List<AnimationRange> ranges;
  final ValueChanged<AnimationController> onControllerCreated;
  final VoidCallback? onEnd;
  final VoidCallback? onFinally;

  @override
  State<_ExternalControllerHarness> createState() =>
      _ExternalControllerHarnessState();
}

class _ExternalControllerHarnessState extends State<_ExternalControllerHarness>
    with TickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: RangeSequenceWidget.totalDuration(widget.ranges),
    );
    widget.onControllerCreated(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _TestRangeSequenceWidget(
      controller: _controller,
      ranges: widget.ranges,
      onFinally: widget.onFinally,
      child: const SizedBox(),
    );
  }
}

void main() {
  group('RangeSequenceWidget', () {
    test('asserts when ranges is empty', () {
      expect(
        () => _TestRangeSequenceWidget(
          ranges: const [],
          child: const SizedBox(),
        ),
        throwsAssertionError,
      );
    });

    test('totalDuration calculates sum of range durations', () {
      final ranges = [
        const AnimationRange(
          begin: 0.0,
          end: 100.0,
          duration: Duration(milliseconds: 300),
        ),
        const AnimationRange(
          begin: 100.0,
          end: 200.0,
          duration: Duration(milliseconds: 700),
        ),
      ];

      expect(
        RangeSequenceWidget.totalDuration(ranges),
        const Duration(milliseconds: 1000),
      );
    });
  });

  group('RangeSequenceState lifecycle and execution', () {
    testWidgets(
      'runs internal controller automatically, triggers onEnd and onFinally',
      (tester) async {
        var firstEnded = false;
        var secondEnded = false;
        var finallyCalled = false;

        final ranges = [
          AnimationRange(
            begin: 0.0,
            end: 50.0,
            duration: const Duration(milliseconds: 100),
            onEnd: () => firstEnded = true,
          ),
          AnimationRange(
            begin: 50.0,
            end: 100.0,
            duration: const Duration(milliseconds: 100),
            onEnd: () => secondEnded = true,
          ),
        ];

        await tester.pumpWidget(
          _TestRangeSequenceWidget(
            ranges: ranges,
            onFinally: () => finallyCalled = true,
            child: const SizedBox(),
          ),
        );

        expect(firstEnded, isFalse);
        expect(secondEnded, isFalse);
        expect(finallyCalled, isFalse);

        await tester.pump(const Duration(milliseconds: 110));
        expect(firstEnded, isTrue);
        expect(secondEnded, isFalse);

        await tester.pump(const Duration(milliseconds: 100));
        expect(secondEnded, isTrue);
        expect(finallyCalled, isTrue);
      },
    );

    testWidgets('respects external controller and does not auto-forward', (
      tester,
    ) async {
      late AnimationController externalController;
      var firstEnded = false;
      var finallyCalled = false;

      final ranges = [
        AnimationRange(
          begin: 0.0,
          end: 100.0,
          duration: const Duration(milliseconds: 200),
          onEnd: () => firstEnded = true,
        ),
      ];

      await tester.pumpWidget(
        _ExternalControllerHarness(
          ranges: ranges,
          onEnd: () => firstEnded = true,
          onFinally: () => finallyCalled = true,
          onControllerCreated: (c) => externalController = c,
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));
      expect(externalController.value, 0.0);
      expect(firstEnded, isFalse);

      externalController.value = 1.0;
      await tester.pump();

      expect(firstEnded, isTrue);
      expect(finallyCalled, isTrue);
    });

    testWidgets(
      'didUpdateWidget detaches and reattaches on ranges or controller change',
      (tester) async {
        final initialRanges = [
          const AnimationRange(
            begin: 0.0,
            end: 50.0,
            duration: Duration(milliseconds: 100),
          ),
        ];

        final updatedRanges = [
          const AnimationRange(
            begin: 0.0,
            end: 100.0,
            duration: Duration(milliseconds: 300),
          ),
        ];

        await tester.pumpWidget(
          _TestRangeSequenceWidget(
            ranges: initialRanges,
            child: const SizedBox(),
          ),
        );

        // Unchanged widget: branches to false, no re-attach
        await tester.pumpWidget(
          _TestRangeSequenceWidget(
            ranges: initialRanges,
            child: const SizedBox(),
          ),
        );

        // Changed ranges: branches to true, re-attaches new ticker
        await tester.pumpWidget(
          _TestRangeSequenceWidget(
            ranges: updatedRanges,
            child: const SizedBox(),
          ),
        );

        await tester.pump(const Duration(milliseconds: 350));
      },
    );

    testWidgets(
      'does not trigger onEnd when scrubbed backward or backward playback',
      (tester) async {
        var endCallCount = 0;

        final ranges = [
          AnimationRange(
            begin: 0.0,
            end: 100.0,
            duration: const Duration(milliseconds: 100),
            onEnd: () => endCallCount++,
          ),
        ];

        late AnimationController controller;

        await tester.pumpWidget(
          _ExternalControllerHarness(
            ranges: ranges,
            onControllerCreated: (c) => controller = c,
          ),
        );

        controller.value = 1.0;
        await tester.pump();
        expect(endCallCount, 1);

        controller.value = 0.0;
        await tester.pump();
        expect(endCallCount, 1);
      },
    );

    testWidgets('disposes cleanly without active ticker leaks', (
      tester,
    ) async {
      final ranges = [
        const AnimationRange(
          begin: 0.0,
          end: 100.0,
          duration: Duration(milliseconds: 100),
        ),
      ];

      await tester.pumpWidget(
        _TestRangeSequenceWidget(
          ranges: ranges,
          child: const SizedBox(),
        ),
      );

      await tester.pumpWidget(const SizedBox());
      await tester.pump();

      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });
}
