// packages/datetime_keeper/test/date_time_keeper_negative_rate_test.dart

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

  test('-0.5x runs backwards at half speed', () {
    final keeper = keeperAt(noon, -0.5);
    source.advance(tenMinutes);
    expect(keeper.toUtc(), DateTime.utc(2027, 1, 1, 11, 55));
    expect(keeper.rate, -0.5);
  });

  test('-2x runs backwards over midnight, new year and the epoch', () {
    final keeper = keeperAt(DateTime.utc(1970, 1, 1, 0, 10), -2);
    source.advance(tenMinutes);
    expect(keeper.toUtc(), DateTime.utc(1969, 12, 31, 23, 50));
  });

  test('add gives an earlier time and subtract a later one', () {
    final keeper = keeperAt(DateTime.utc(2027, 1, 1, 12, 20), -0.5);
    expect(keeper.add(hour).toUtc(), DateTime.utc(2027, 1, 1, 11, 50));
    expect(keeper.subtract(hour).toUtc(), DateTime.utc(2027, 1, 1, 12, 50));
  });

  test('add is what the clock reads later', () {
    final keeper = keeperAt(noon, -0.5);
    final predicted = keeper.add(hour);
    source.advance(hour);
    expect(keeper.now(), predicted);
  });

  test('can be paused and resumed', () {
    final keeper = keeperAt(noon, -0.5)..pause();
    source.advance(hour);
    expect(keeper.toUtc(), noon);
    keeper.resume();
    source.advance(tenMinutes);
    expect(keeper.toUtc(), DateTime.utc(2027, 1, 1, 11, 55));
  });
}
