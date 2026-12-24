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
        key: _boxKey,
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
    this.onFinally,
  });

  final List<AnimationRange> ranges;
  final ValueChanged<AnimationController> onControllerCreated;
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

const ValueKey<String> _boxKey = ValueKey('animated_box');

/// The current animation value, as rendered by [_TestRangeSequenceWidget].
double? _boxHeight(WidgetTester tester) =>
    tester.widget<SizedBox>(find.byKey(_boxKey)).height;

/// A fresh, non-const list on every call: equal contents, new identity.
List<AnimationRange> _linearRanges({
  double end = 100,
  Duration duration = const Duration(milliseconds: 200),
  VoidCallback? onEnd,
}) => [
  AnimationRange(begin: 0, end: end, duration: duration, onEnd: onEnd),
];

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

    testWidgets('asserts when a range duration is not positive', (
      tester,
    ) async {
      await tester.pumpWidget(
        _TestRangeSequenceWidget(
          ranges: const [
            AnimationRange(
              begin: 0,
              end: 50,
              duration: Duration(milliseconds: 100),
            ),
            AnimationRange(begin: 50, end: 100, duration: Duration.zero),
          ],
          child: const SizedBox(),
        ),
      );

      expect(
        tester.takeException(),
        isA<AssertionError>().having(
          (e) => e.message,
          'message',
          contains('ranges[1].duration must be greater than Duration.zero'),
        ),
      );
    });

    group('didUpdateWidget with an internal controller', () {
      testWidgets('keeps the playback position when rebuilt with an equal '
          'ranges list', (tester) async {
        var finallyCalls = 0;
        Widget build() => _TestRangeSequenceWidget(
          ranges: _linearRanges(),
          onFinally: () => finallyCalls++,
          child: const SizedBox(),
        );

        await tester.pumpWidget(build());
        await tester.pump(const Duration(milliseconds: 100));
        expect(_boxHeight(tester), closeTo(50, 1));

        // A new list with equal contents must not restart playback.
        await tester.pumpWidget(build());
        expect(_boxHeight(tester), closeTo(50, 1));

        await tester.pump(const Duration(milliseconds: 100));
        expect(_boxHeight(tester), 100);

        // The controller reports completion on the tick after it reaches
        // the end, so one more frame is needed before onFinally fires.
        await tester.pumpAndSettle();
        expect(finallyCalls, 1);
      });

      testWidgets('keeps the playback position and re-times the remainder '
          'when the ranges change mid-flight', (tester) async {
        var finallyCalls = 0;
        Widget build(Duration duration) => _TestRangeSequenceWidget(
          ranges: _linearRanges(duration: duration),
          onFinally: () => finallyCalls++,
          child: const SizedBox(),
        );

        await tester.pumpWidget(build(const Duration(milliseconds: 200)));
        await tester.pump(const Duration(milliseconds: 100));
        expect(_boxHeight(tester), closeTo(50, 1));

        // Half way through, double the total: 200 ms now remain.
        await tester.pumpWidget(build(const Duration(milliseconds: 400)));
        expect(_boxHeight(tester), closeTo(50, 1));

        await tester.pump(const Duration(milliseconds: 100));
        expect(_boxHeight(tester), closeTo(75, 1));
        expect(finallyCalls, 0);

        await tester.pump(const Duration(milliseconds: 100));
        expect(_boxHeight(tester), 100);

        // The controller reports completion on the tick after it reaches
        // the end, so one more frame is needed before onFinally fires.
        await tester.pumpAndSettle();
        expect(finallyCalls, 1);
      });

      testWidgets('applies new ranges without replaying once playback has '
          'finished', (tester) async {
        var finallyCalls = 0;
        Widget build(double end) => _TestRangeSequenceWidget(
          ranges: _linearRanges(end: end),
          onFinally: () => finallyCalls++,
          child: const SizedBox(),
        );

        await tester.pumpWidget(build(100));
        await tester.pumpAndSettle();
        expect(_boxHeight(tester), 100);
        expect(finallyCalls, 1);

        await tester.pumpWidget(build(40));
        expect(_boxHeight(tester), 40);
        expect(tester.binding.hasScheduledFrame, isFalse);

        await tester.pump(const Duration(milliseconds: 500));
        expect(_boxHeight(tester), 40);
        expect(finallyCalls, 1);
      });
    });

    group('didUpdateWidget with an external controller', () {
      testWidgets('re-times the sequence and leaves the controller alone when '
          'the ranges change', (tester) async {
        late AnimationController controller;
        Widget build(List<AnimationRange> ranges) => _ExternalControllerHarness(
          ranges: ranges,
          onControllerCreated: (c) => controller = c,
        );

        await tester.pumpWidget(build(_linearRanges()));
        controller.value = 0.5;
        await tester.pump();
        expect(_boxHeight(tester), closeTo(50, 1));

        await tester.pumpWidget(
          build(
            _linearRanges(
              end: 200,
              duration: const Duration(milliseconds: 400),
            ),
          ),
        );

        expect(_boxHeight(tester), closeTo(100, 1));
        expect(controller.value, 0.5);
        expect(controller.duration, const Duration(milliseconds: 200));
        expect(controller.isAnimating, isFalse);
      });

      testWidgets('dispatches onEnd from the ranges currently supplied', (
        tester,
      ) async {
        late AnimationController controller;
        var firstCalls = 0;
        var secondCalls = 0;
        Widget build(VoidCallback onEnd) => _ExternalControllerHarness(
          ranges: _linearRanges(onEnd: onEnd),
          onControllerCreated: (c) => controller = c,
        );

        await tester.pumpWidget(build(() => firstCalls++));
        await tester.pumpWidget(build(() => secondCalls++));

        controller.value = 1;
        await tester.pump();

        expect(firstCalls, 0);
        expect(secondCalls, 1);
      });
    });

    group('didUpdateWidget when the controller changes', () {
      testWidgets('moves from an internal controller to an external one and '
          'back', (tester) async {
        final external = AnimationController(
          vsync: const TestVSync(),
          duration: const Duration(milliseconds: 200),
        );
        addTearDown(external.dispose);
        var finallyCalls = 0;
        final ranges = _linearRanges();
        Widget build({AnimationController? controller}) =>
            _TestRangeSequenceWidget(
              controller: controller,
              ranges: ranges,
              onFinally: () => finallyCalls++,
              child: const SizedBox(),
            );

        // Internal: plays on its own.
        await tester.pumpWidget(build());
        await tester.pump(const Duration(milliseconds: 100));
        expect(_boxHeight(tester), closeTo(50, 1));

        // External: follows the supplied controller, which is at rest.
        await tester.pumpWidget(build(controller: external));
        expect(_boxHeight(tester), 0);

        await tester.pump(const Duration(milliseconds: 500));
        expect(_boxHeight(tester), 0);
        expect(finallyCalls, 0);

        external.value = 1;
        await tester.pump();
        expect(_boxHeight(tester), 100);
        expect(finallyCalls, 1);

        // Internal again: a new controller plays from the start.
        await tester.pumpWidget(build());
        expect(_boxHeight(tester), 0);

        await tester.pumpAndSettle();
        expect(_boxHeight(tester), 100);
        expect(finallyCalls, 2);

        // The external controller is no longer listened to.
        external.value = 0;
        await tester.pump();
        expect(_boxHeight(tester), 100);
        expect(finallyCalls, 2);
      });
    });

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
