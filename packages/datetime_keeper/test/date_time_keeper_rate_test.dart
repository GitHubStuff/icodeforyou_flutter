// packages/datetime_keeper/test/date_time_keeper_rate_test.dart

import 'package:datetime_keeper/datetime_keeper.dart';
import 'package:test/test.dart';

import 'fake_time_source.dart';

void main() {
  final noon = DateTime.utc(2027, 1, 1, 12);
  final twelveTwenty = DateTime.utc(2027, 1, 1, 12, 20);
  const hour = Duration(hours: 1);
  late FakeTimeSource source;

  setUp(() => source = FakeTimeSource(DateTime.utc(2026, 12, 28, 9)));

  DateTimeKeeper keeperAt(DateTime? time, double rate) =>
      DateTimeKeeper(reference: time, rate: rate, timeSource: source.read);

  group('rate', () {
    test('is 1.0 by default', () => expect(DateTimeKeeper().rate, 1.0));

    test('is the value passed in', () => expect(keeperAt(noon, 1.5).rate, 1.5));

    for (final bad in [double.nan, double.infinity, double.negativeInfinity]) {
      test('rejects $bad', () {
        expect(() => keeperAt(noon, bad), throwsArgumentError);
      });
    }
  });

  group('the clock', () {
    final readings = {
      2.0: DateTime.utc(2027, 1, 1, 12, 20),
      1.5: DateTime.utc(2027, 1, 1, 12, 15),
      0.5: DateTime.utc(2027, 1, 1, 12, 5),
    };
    for (final MapEntry(key: rate, value: expected) in readings.entries) {
      test('at ${rate}x starts at the reference', () {
        expect(keeperAt(noon, rate).toUtc(), noon);
      });

      test('at ${rate}x after 10 real minutes', () {
        final keeper = keeperAt(noon, rate);
        source.advance(const Duration(minutes: 10));
        expect(keeper.toUtc(), expected);
      });
    }

    test('runs from the current time if there is no reference', () {
      final start = source.current;
      final keeper = keeperAt(null, 2.0);
      source.advance(hour);
      expect(keeper.toUtc(), start.add(hour * 2));
    });

    test('does not drift when it is read often', () {
      final keeper = keeperAt(noon, 1.5);
      for (var i = 0; i < 1001; i++) {
        source.advance(const Duration(microseconds: 1));
        keeper.now();
      }
      // 1001 x 1.5 = 1501.5, rounded once.
      expect(keeper.difference(noon), const Duration(microseconds: 1502));
    });

    test('stays exact over 100 real years', () {
      final keeper = keeperAt(noon, 1.5);
      source.advance(const Duration(days: 36500, microseconds: 2));
      expect(
        keeper.difference(noon),
        const Duration(days: 54750, microseconds: 3),
      );
    });
  });

  group('at 12:20', () {
    final sums = {
      2.0: (DateTime.utc(2027, 1, 1, 14, 20), DateTime.utc(2027, 1, 1, 10, 20)),
      1.5: (DateTime.utc(2027, 1, 1, 13, 50), DateTime.utc(2027, 1, 1, 10, 50)),
    };
    for (final MapEntry(key: rate, value: (after, before)) in sums.entries) {
      test('add 1 hour at ${rate}x', () {
        expect(keeperAt(twelveTwenty, rate).add(hour).toUtc(), after);
      });

      test('subtract 1 hour at ${rate}x', () {
        expect(keeperAt(twelveTwenty, rate).subtract(hour).toUtc(), before);
      });

      test('add at ${rate}x is what the clock reads later', () {
        final keeper = keeperAt(twelveTwenty, rate);
        final predicted = keeper.add(hour);
        source.advance(hour);
        expect(keeper.now(), predicted);
      });
    }

    test('now().add() is not scaled', () {
      final reading = keeperAt(twelveTwenty, 2.0).now();
      expect(reading.add(hour).toUtc(), DateTime.utc(2027, 1, 1, 13, 20));
    });

    test('add and subtract do not move the clock', () {
      final keeper = keeperAt(twelveTwenty, 2.0)
        ..add(hour)
        ..subtract(hour);
      expect(keeper.toUtc(), twelveTwenty);
    });

    test('difference ignores the rate of both clocks', () {
      final first = keeperAt(twelveTwenty, 2.0);
      final second = keeperAt(DateTime.utc(2027, 1, 1, 14, 20), 1.5);
      expect(second.difference(first.now()), hour * 2);
    });
  });
}
