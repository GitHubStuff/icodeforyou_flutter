// packages/datetime_keeper/test/date_time_keeper_pause_test.dart

import 'package:datetime_keeper/datetime_keeper.dart';
import 'package:test/test.dart';

import 'fake_time_source.dart';

void main() {
  final noon = DateTime.utc(2027, 1, 1, 12);
  const hour = Duration(hours: 1);
  const tenMinutes = Duration(minutes: 10);
  late FakeTimeSource source;

  setUp(() => source = FakeTimeSource(DateTime.utc(2026, 12, 28, 9)));

  DateTimeKeeper keeperAt(DateTime time, double rate) =>
      DateTimeKeeper(reference: time, rate: rate, timeSource: source.read);

  group('a rate of 0', () {
    test('stands still but is not paused', () {
      final keeper = keeperAt(noon, 0);
      source.advance(hour);
      expect(keeper.toUtc(), noon);
      expect(keeper.isPaused, isFalse);
    });

    test('add and subtract give the current time', () {
      final keeper = keeperAt(noon, 0);
      expect(keeper.add(hour).toUtc(), noon);
      expect(keeper.subtract(hour).toUtc(), noon);
    });
  });

  group('pause', () {
    test('is off at first', () => expect(keeperAt(noon, 2).isPaused, isFalse));

    test('stops the clock where it is and keeps the rate', () {
      final keeper = keeperAt(noon, 2);
      source.advance(tenMinutes);
      keeper.pause();
      source.advance(hour);
      expect(keeper.toUtc(), DateTime.utc(2027, 1, 1, 12, 20));
      expect(keeper.isPaused, isTrue);
      expect(keeper.rate, 2);
    });

    test('add and subtract give the current time', () {
      final keeper = keeperAt(noon, 2)..pause();
      expect(keeper.add(hour).toUtc(), noon);
      expect(keeper.subtract(hour).toUtc(), noon);
    });

    test('ignores changes to the device clock', () {
      final keeper = keeperAt(noon, 1)..pause();
      source.advance(const Duration(days: -3));
      expect(keeper.toUtc(), noon);
    });

    test('twice is the same as once', () {
      final keeper = keeperAt(noon, 2)..pause();
      source.advance(hour);
      keeper.pause();
      expect(keeper.toUtc(), noon);
      keeper.resume();
      expect(keeper.isPaused, isFalse);
    });
  });

  group('resume', () {
    test('goes on from the paused time at the same rate', () {
      final keeper = keeperAt(noon, 1.5)..pause();
      source.advance(hour);
      keeper.resume();
      expect(keeper.toUtc(), noon);
      source.advance(tenMinutes);
      expect(keeper.toUtc(), DateTime.utc(2027, 1, 1, 12, 15));
    });

    test('does nothing if the clock is running', () {
      final keeper = keeperAt(noon, 2);
      source.advance(tenMinutes);
      keeper.resume();
      source.advance(tenMinutes);
      expect(keeper.toUtc(), DateTime.utc(2027, 1, 1, 12, 40));
    });
  });
}
