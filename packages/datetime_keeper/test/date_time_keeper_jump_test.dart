// packages/datetime_keeper/test/date_time_keeper_jump_test.dart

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

  group('jumpTo', () {
    final target = DateTime.utc(2030, 6, 1, 8, 0, 0, 0, 1);

    test('moves the clock and keeps the rate', () {
      final keeper = keeperAt(noon, 2);
      source.advance(tenMinutes);
      keeper.jumpTo(target);
      expect(keeper.toUtc(), target);
      expect(keeper.rate, 2);
      source.advance(tenMinutes);
      expect(keeper.toUtc(), target.add(tenMinutes * 2));
    });

    test('can go back in time', () {
      final keeper = keeperAt(noon, 1)..jumpTo(DateTime.utc(1900));
      expect(keeper.toUtc(), DateTime.utc(1900));
    });

    test('accepts a local time', () {
      final local = DateTime(2027, 7, 1, 12);
      expect((keeperAt(noon, 1)..jumpTo(local)).now(), local);
    });

    test('while paused stays paused', () {
      final keeper = keeperAt(noon, 2)
        ..pause()
        ..jumpTo(target);
      source.advance(hour);
      expect(keeper.isPaused, isTrue);
      expect(keeper.toUtc(), target);
      keeper.resume();
      source.advance(tenMinutes);
      expect(keeper.toUtc(), target.add(tenMinutes * 2));
    });
  });
}
