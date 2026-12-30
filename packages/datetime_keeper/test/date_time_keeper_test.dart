// packages/datetime_keeper/test/date_time_keeper_test.dart

import 'package:datetime_keeper/datetime_keeper.dart';
import 'package:test/test.dart';

import 'fake_time_source.dart';

void main() {
  final realStart = DateTime.utc(2026, 12, 28, 9);
  final reference = DateTime.utc(2027, 1, 1, 12, 20, 30, 456, 789);
  late FakeTimeSource source;

  setUp(() => source = FakeTimeSource(realStart));

  DateTimeKeeper keeperAt(DateTime? time) =>
      DateTimeKeeper(reference: time, timeSource: source.read);

  group('with no arguments', () {
    test('reads the device clock', () {
      final before = DateTime.now();
      final reading = DateTimeKeeper().now();
      final after = DateTime.now();

      expect(reading.isBefore(before), isFalse);
      expect(reading.isAfter(after), isFalse);
    });

    test('follows the time source exactly', () {
      final keeper = keeperAt(null);
      expect(keeper.toUtc(), realStart);

      source.advance(const Duration(hours: 3, microseconds: 7));
      expect(keeper.toUtc(), source.current);
    });

    test('reads the time source once when created', () {
      keeperAt(null);
      expect(source.readCount, 1);
    });
  });

  group('with a reference time', () {
    test('starts at the reference, to the microsecond', () {
      expect(keeperAt(reference).toUtc(), reference);
    });

    test('moves one second for each real second', () {
      final keeper = keeperAt(reference);
      source.advance(const Duration(seconds: 10));
      expect(keeper.toUtc(), reference.add(const Duration(seconds: 10)));
    });

    test('accepts a local reference', () {
      final local = DateTime(2027, 7, 1, 12);
      final keeper = keeperAt(local);
      expect(keeper.now(), local);
      expect(keeper.toUtc(), local.toUtc());
    });

    test('works before the epoch', () {
      final old = DateTime.utc(1912, 4, 15, 2, 20, 0, 0, 1);
      final keeper = keeperAt(old);
      source.advance(const Duration(days: 1));
      expect(keeper.toUtc(), old.add(const Duration(days: 1)));
    });

    test('follows the device clock when it is set back', () {
      final keeper = keeperAt(reference);
      source.advance(const Duration(hours: -1));
      expect(keeper.toUtc(), reference.subtract(const Duration(hours: 1)));
    });
  });

  group('readings', () {
    test('now and toLocal are local, toUtc is UTC', () {
      final keeper = keeperAt(reference);
      expect(keeper.now().isUtc, isFalse);
      expect(keeper.toLocal(), keeper.now());
      expect(keeper.toUtc().isUtc, isTrue);
      expect(keeper.toUtc().isAtSameMomentAs(keeper.now()), isTrue);
    });

    test('a reading does not change as the clock moves', () {
      final keeper = keeperAt(reference);
      final reading = keeper.toUtc();
      source.advance(const Duration(seconds: 1));
      expect(reading, reference);
      expect(keeper.toUtc(), isNot(reading));
    });
  });

  group('matches DateTime for', () {
    // Winter and summer, so that both offsets of a time zone are covered.
    final moments = {
      'winter': reference.toLocal(),
      'summer': DateTime(2027, 7, 4, 23, 59, 58, 1, 2),
    };
    const hour = Duration(hours: 1);

    final members =
        <String, (Object?, Object?) Function(DateTimeKeeper, DateTime)>{
          'year': (k, d) => (k.year, d.year),
          'month': (k, d) => (k.month, d.month),
          'day': (k, d) => (k.day, d.day),
          'hour': (k, d) => (k.hour, d.hour),
          'minute': (k, d) => (k.minute, d.minute),
          'second': (k, d) => (k.second, d.second),
          'millisecond': (k, d) => (k.millisecond, d.millisecond),
          'microsecond': (k, d) => (k.microsecond, d.microsecond),
          'weekday': (k, d) => (k.weekday, d.weekday),
          'millisecondsSinceEpoch': (k, d) =>
              (k.millisecondsSinceEpoch, d.millisecondsSinceEpoch),
          'microsecondsSinceEpoch': (k, d) =>
              (k.microsecondsSinceEpoch, d.microsecondsSinceEpoch),
          'isUtc': (k, d) => (k.isUtc, d.isUtc),
          'timeZoneName': (k, d) => (k.timeZoneName, d.timeZoneName),
          'timeZoneOffset': (k, d) => (k.timeZoneOffset, d.timeZoneOffset),
          'toString': (k, d) => (k.toString(), d.toString()),
          'toIso8601String': (k, d) =>
              (k.toIso8601String(), d.toIso8601String()),
          'add': (k, d) => (k.add(hour), d.add(hour)),
          'subtract': (k, d) => (k.subtract(hour), d.subtract(hour)),
          'copyWith': (k, d) => (
            k.copyWith(month: 2, minute: 5),
            d.copyWith(month: 2, minute: 5),
          ),
          'copyWith every part': (k, d) => (
            k.copyWith(
              year: 1,
              month: 2,
              day: 3,
              hour: 4,
              minute: 5,
              second: 6,
              millisecond: 7,
              microsecond: 8,
              isUtc: true,
            ),
            DateTime.utc(1, 2, 3, 4, 5, 6, 7, 8),
          ),
        };

    for (final MapEntry(key: season, value: moment) in moments.entries) {
      for (final MapEntry(key: name, value: read) in members.entries) {
        test('$name in $season', () {
          final (actual, expected) = read(keeperAt(moment), moment);
          expect(actual, expected);
        });
      }
    }
  });

  group('comparing', () {
    final earlier = reference.subtract(const Duration(microseconds: 1));
    final later = reference.add(const Duration(microseconds: 1));

    test('isBefore, isAfter, isAtSameMomentAs and compareTo', () {
      final keeper = keeperAt(reference);
      expect([earlier, reference, later].map(keeper.isBefore), [
        false,
        false,
        true,
      ]);
      expect([earlier, reference, later].map(keeper.isAfter), [
        true,
        false,
        false,
      ]);
      expect([earlier, reference, later].map(keeper.isAtSameMomentAs), [
        false,
        true,
        false,
      ]);
      expect([earlier, reference, later].map((t) => keeper.compareTo(t).sign), [
        1,
        0,
        -1,
      ]);
    });

    test('difference is the time between two readings', () {
      final first = keeperAt(DateTime.utc(2027, 1, 1, 12, 20));
      final second = keeperAt(DateTime.utc(2027, 1, 1, 14, 20));
      expect(second.difference(first.now()), const Duration(hours: 2));
      expect(first.difference(second.now()), const Duration(hours: -2));
    });

    test('a keeper equals only itself', () {
      final keeper = keeperAt(reference);
      final set = {keeper};
      source.advance(const Duration(days: 1));
      expect(set.contains(keeper), isTrue);
      expect(keeper == keeperAt(source.current), isFalse);
    });
  });
}
