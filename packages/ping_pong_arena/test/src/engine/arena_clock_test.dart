// packages/ping_pong_arena/test/src/engine/arena_clock_test.dart

import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ping_pong_arena/src/engine/arena_clock.dart' show ArenaClock;

void main() {
  const frame = Duration(milliseconds: 16);

  group('ArenaClock', () {
    testWidgets('reports the time of each frame while it runs', (tester) async {
      final steps = <Duration>[];
      final clock = ArenaClock(tester, steps.add);
      await tester.pump(frame);
      expect(steps, isEmpty);

      clock.start();
      await tester.pump();
      await tester.pump(frame);
      await tester.pump(frame * 2);
      expect(steps, [Duration.zero, frame, frame * 2]);

      clock.stop();
      await tester.pump(frame);
      expect(steps, hasLength(3));
      clock.dispose();
    });

    testWidgets('never reports more than the longest step', (tester) async {
      final steps = <Duration>[];
      final clock = ArenaClock(tester, steps.add)..start();
      await tester.pump();
      await tester.pump(const Duration(minutes: 1));
      await tester.pump(frame);

      expect(steps, [Duration.zero, ArenaClock.longestStep, frame]);
      clock.dispose();
    });

    testWidgets('starting again does not count the time between', (
      tester,
    ) async {
      final steps = <Duration>[];
      final clock = ArenaClock(tester, steps.add)..start();
      await tester.pump();
      await tester.pump(frame);
      clock.stop();
      await tester.pump(frame);
      clock.start();
      await tester.pump();
      await tester.pump(frame);

      expect(steps, [Duration.zero, frame, Duration.zero, frame]);
      clock.dispose();
    });

    testWidgets('starting twice changes nothing', (tester) async {
      final steps = <Duration>[];
      final clock = ArenaClock(tester, steps.add)..start();
      await tester.pump();
      await tester.pump(frame);
      clock.start();
      await tester.pump(frame);

      expect(steps, [Duration.zero, frame, frame]);
      clock.dispose();
    });

    testWidgets('dispose releases its ticker', (tester) async {
      late Ticker ticker;
      ArenaClock(_Vsync((created) => ticker = created), (_) {})
        ..start()
        ..dispose();

      expect(ticker.isActive, isFalse);
    });
  });
}

class _Vsync implements TickerProvider {
  const _Vsync(this._onCreated);

  final void Function(Ticker ticker) _onCreated;

  @override
  Ticker createTicker(void Function(Duration elapsed) onTick) {
    final ticker = Ticker(onTick);
    _onCreated(ticker);
    return ticker;
  }
}
