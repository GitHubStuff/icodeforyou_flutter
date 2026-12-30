// packages/datetime_keeper/test/date_time_keeper_change_test.dart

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

  group('changing the rate', () {
    test('does not make the time jump', () {
      final keeper = keeperAt(noon, 2);
      source.advance(tenMinutes);
      for (final rate in [1.5, 0.0, -0.5, 100.0, 1.0]) {
        keeper.rate = rate;
        expect(keeper.rate, rate);
        expect(keeper.toUtc(), DateTime.utc(2027, 1, 1, 12, 20));
      }
    });

    test('applies only from that moment on', () {
      final keeper = keeperAt(noon, 1);
      source.advance(tenMinutes); // 12:10
      keeper.rate = 2;
      source.advance(tenMinutes); // 12:30
      keeper.rate = -0.5;
      source.advance(tenMinutes); // 12:25
      keeper.rate = 0;
      source.advance(tenMinutes); // 12:25
      keeper.rate = 1.5;
      source.advance(tenMinutes); // 12:40
      expect(keeper.toUtc(), DateTime.utc(2027, 1, 1, 12, 40));
    });

    test('changes what add gives', () {
      final keeper = keeperAt(noon, 1)..rate = 2;
      expect(keeper.add(hour).toUtc(), DateTime.utc(2027, 1, 1, 14));
    });

    test('while paused takes effect on resume', () {
      final keeper = keeperAt(noon, 2)
        ..pause()
        ..rate = 1.5;
      source.advance(hour);
      expect(keeper.isPaused, isTrue);
      expect(keeper.toUtc(), noon);
      keeper.resume();
      source.advance(tenMinutes);
      expect(keeper.toUtc(), DateTime.utc(2027, 1, 1, 12, 15));
    });

    for (final bad in [double.nan, double.infinity, double.negativeInfinity]) {
      test('to $bad is rejected and changes nothing', () {
        final keeper = keeperAt(noon, 2);
        expect(() => keeper.rate = bad, throwsArgumentError);
        source.advance(tenMinutes);
        expect(keeper.rate, 2);
        expect(keeper.toUtc(), DateTime.utc(2027, 1, 1, 12, 20));
      });
    }
  });
}
