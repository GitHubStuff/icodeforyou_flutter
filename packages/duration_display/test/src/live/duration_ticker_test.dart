// packages/duration_display/test/src/live/duration_ticker_test.dart

import 'package:duration_display/duration_display.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

final DateTime _launch = DateTime.utc(2026);

/// A clock that starts at [_launch] and follows the test's fake time.
class _TestClock {
  new(this._tester) : _since = _tester.binding.clock.now();

  final WidgetTester _tester;
  DateTime _since;
  DateTime _reading = _launch;
  double _rate = 1;

  DateTime now() =>
      _reading.add((_tester.binding.clock.now().difference(_since)) * _rate);

  void runAt(double rate) {
    jumpTo(now());
    _rate = rate;
  }

  void jumpTo(DateTime time) {
    _since = _tester.binding.clock.now();
    _reading = time;
  }
}

void main() {
  late int builds;

  setUp(() => builds = 0);

  Widget ticker({
    required ValueGetter<DateTime> end,
    ValueGetter<DateTime>? start,
    Duration checkEvery = const Duration(milliseconds: 100),
    bool enabled = true,
  }) => Directionality(
    textDirection: TextDirection.ltr,
    child: TickerMode(
      enabled: enabled,
      child: DurationTicker.between(
        start: start ?? () => _launch,
        end: end,
        checkEvery: checkEvery,
        builder: (context, value) {
          builds++;
          return DurationThumbnail(value: value);
        },
      ),
    ),
  );

  testWidgets('counts up and builds once per second', (tester) async {
    final clock = _TestClock(tester);
    await tester.pumpWidget(ticker(end: clock.now));
    expect(find.text('0s'), findsOneWidget);

    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('3s'), findsOneWidget);
    expect(builds, 4);
  });

  testWidgets('counts down and goes below zero', (tester) async {
    final clock = _TestClock(tester);
    final deadline = _launch.add(const Duration(seconds: 2));
    await tester.pumpWidget(ticker(start: clock.now, end: () => deadline));
    expect(find.text('2s'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1100));
    expect(find.text('0s'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1900));
    expect(find.text('-1s'), findsOneWidget);
  });

  testWidgets('follows the speed, stops and jumps of a clock', (tester) async {
    final clock = _TestClock(tester);
    await tester.pumpWidget(ticker(end: clock.now));

    clock.runAt(60);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('2m'), findsOneWidget);

    clock.runAt(0);
    final before = builds;
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('2m'), findsOneWidget);
    expect(builds, before);

    clock.jumpTo(DateTime.utc(2027, 3));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('1y 2mo'), findsOneWidget);

    clock
      ..jumpTo(_launch.add(const Duration(seconds: 10)))
      ..runAt(-1);
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('6s'), findsOneWidget);
  });

  testWidgets('checks as often as asked, also after a change', (tester) async {
    final clock = _TestClock(tester);
    const minute = Duration(minutes: 1);
    await tester.pumpWidget(ticker(end: clock.now, checkEvery: minute));
    await tester.pump(const Duration(seconds: 59));
    expect(find.text('0s'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('1m'), findsOneWidget);

    await tester.pumpWidget(ticker(end: clock.now));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('1m 1s'), findsOneWidget);
  });

  testWidgets('shows a new clock at once', (tester) async {
    await tester.pumpWidget(ticker(end: () => _launch));
    await tester.pumpWidget(ticker(end: () => DateTime.utc(2027)));
    expect(find.text('1y'), findsOneWidget);
  });

  testWidgets('rests while TickerMode is off, then catches up', (tester) async {
    final clock = _TestClock(tester);
    var reads = 0;
    DateTime end() {
      reads++;
      return clock.now();
    }

    await tester.pumpWidget(ticker(end: end, enabled: false));
    final before = reads;
    await tester.pump(const Duration(seconds: 5));
    expect(reads, before);

    await tester.pumpWidget(ticker(end: end));
    expect(find.text('5s'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('6s'), findsOneWidget);
  });

  testWidgets('stops reading once removed', (tester) async {
    var reads = 0;
    DateTime end() {
      reads++;
      return _launch;
    }

    await tester.pumpWidget(ticker(end: end));
    await tester.pumpWidget(const SizedBox());
    final before = reads;
    await tester.pump(const Duration(seconds: 5));
    expect(reads, before);
  });

  group('from a duration', () {
    const fiveMinutes = CalendarDuration(minutes: 5);

    Widget count({
      required ValueGetter<DateTime> clock,
      CalendarDuration value = fiveMinutes,
      bool countDown = false,
    }) => Directionality(
      textDirection: TextDirection.ltr,
      child: DurationTicker(
        value: value,
        countDown: countDown,
        clock: clock,
        builder: (context, value) => DurationThumbnail(value: value),
      ),
    );

    testWidgets('counts on at the speed of its clock', (tester) async {
      final clock = _TestClock(tester);
      await tester.pumpWidget(count(clock: clock.now));
      expect(find.text('5m'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('5m 3s'), findsOneWidget);
      clock.runAt(-1);
      await tester.pump(const Duration(seconds: 4));
      expect(find.text('4m 59s'), findsOneWidget);
    });

    testWidgets('uses the device clock unless told otherwise', (tester) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: DurationTicker(
            value: fiveMinutes,
            builder: (context, value) => DurationThumbnail(value: value),
          ),
        ),
      );
      expect(find.text('5m'), findsOneWidget);
    });

    testWidgets('goes on when rebuilt, starts over when changed', (
      tester,
    ) async {
      final clock = _TestClock(tester);
      await tester.pumpWidget(count(clock: clock.now, countDown: true));
      await tester.pump(const Duration(seconds: 2));
      DateTime sameClock() => clock.now();
      await tester.pumpWidget(count(clock: sameClock, countDown: true));
      expect(find.text('4m 58s'), findsOneWidget);

      await tester.pumpWidget(count(clock: clock.now));
      expect(find.text('5m'), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      const hour = CalendarDuration(hours: 1);
      await tester.pumpWidget(count(clock: clock.now, value: hour));
      expect(find.text('1h'), findsOneWidget);
    });

    test('rejects a checkEvery of zero', () {
      expect(
        () => DurationTicker(
          value: fiveMinutes,
          checkEvery: Duration.zero,
          builder: (context, value) => const SizedBox(),
        ),
        throwsAssertionError,
      );
    });
  });

  test('rejects a checkEvery of zero', () {
    expect(
      () => ticker(end: () => _launch, checkEvery: Duration.zero),
      throwsAssertionError,
    );
  });
}
