// packages/duration_display/test/src/model/calendar_duration_test.dart

import 'dart:math' as math;

import 'package:duration_display/duration_display.dart';
import 'package:flutter_test/flutter_test.dart';

/// The units of [duration], from years to seconds.
List<int> unitsOf(CalendarDuration duration) => [
  for (final unit in DurationUnit.values) duration.valueOf(unit),
];

void main() {
  group('a custom duration', () {
    test('holds exactly what it is given', () {
      const duration = CalendarDuration(
        years: 27,
        months: 3,
        weeks: 2,
        days: 11,
        hours: 6,
        minutes: 90,
        seconds: 15,
      );
      expect(unitsOf(duration), [27, 3, 2, 11, 6, 90, 15]);
      expect(duration.isNegative, isFalse);
    });

    test('is zero by default', () {
      expect(const CalendarDuration().isZero, isTrue);
      expect(const CalendarDuration(seconds: 1).isZero, isFalse);
    });

    test('of zero is never negative', () {
      expect(const CalendarDuration(isNegative: true).isNegative, isFalse);
      expect(
        const CalendarDuration(days: 1, isNegative: true).isNegative,
        isTrue,
      );
    });

    test('rejects a negative number in any unit', () {
      final attempts = <CalendarDuration Function()>[
        () => CalendarDuration(years: -1),
        () => CalendarDuration(months: -1),
        () => CalendarDuration(weeks: -1),
        () => CalendarDuration(days: -1),
        () => CalendarDuration(hours: -1),
        () => CalendarDuration(minutes: -1),
        () => CalendarDuration(seconds: -1),
      ];
      for (final attempt in attempts) {
        expect(attempt, throwsAssertionError);
      }
    });
  });

  group('between', () {
    test('splits the time into calendar units and weeks', () {
      final duration = CalendarDuration.between(
        DateTime.utc(2024),
        DateTime.utc(2026, 3, 12, 6, 30, 15),
      );
      expect(unitsOf(duration), [2, 2, 1, 4, 6, 30, 15]);
    });

    test('rolls a missing day over into the next month', () {
      final start = DateTime.utc(2026, 1, 31);
      expect(
        unitsOf(CalendarDuration.between(start, DateTime.utc(2026, 2, 28))),
        [0, 0, 4, 0, 0, 0, 0],
      );
      expect(
        unitsOf(CalendarDuration.between(start, DateTime.utc(2026, 3, 3))),
        [0, 1, 0, 0, 0, 0, 0],
      );
    });

    test('compares local times by the calendar, in any time zone', () {
      final duration = CalendarDuration.between(
        DateTime(2026),
        DateTime(2026, 3),
      );
      expect(unitsOf(duration), [0, 2, 0, 0, 0, 0, 0]);
    });

    test('is negative when the end is first', () {
      final start = DateTime.utc(2026, 1, 4, 4);
      final duration = CalendarDuration.between(start, DateTime.utc(2026));
      expect(unitsOf(duration), [0, 0, 0, 3, 4, 0, 0]);
      expect(duration.isNegative, isTrue);
    });

    test('rounds down to whole seconds, and is then not negative', () {
      final start = DateTime.utc(2026, 1, 1, 0, 0, 0, 999);
      final duration = CalendarDuration.between(start, DateTime.utc(2026));
      expect(duration.isZero, isTrue);
      expect(duration.isNegative, isFalse);
    });

    test('rejects a mix of UTC and local', () {
      expect(
        () => CalendarDuration.between(DateTime.utc(2026), DateTime(2026)),
        throwsArgumentError,
      );
      expect(
        () => CalendarDuration.between(DateTime(2026), DateTime.utc(2026)),
        throwsArgumentError,
      );
    });
  });

  group('fromDuration', () {
    test('uses weeks as its largest unit', () {
      final duration = CalendarDuration.fromDuration(
        const Duration(days: 400, hours: 25, minutes: 61, seconds: 61),
      );
      // 401 days, 2 hours, 2 minutes and 1 second.
      expect(unitsOf(duration), [0, 0, 57, 2, 2, 2, 1]);
    });

    test('keeps the direction', () {
      final duration = CalendarDuration.fromDuration(
        const Duration(days: -3, hours: -4),
      );
      expect(unitsOf(duration), [0, 0, 0, 3, 4, 0, 0]);
      expect(duration.isNegative, isTrue);
    });

    test('of less than a second is zero and not negative', () {
      final duration = CalendarDuration.fromDuration(
        const Duration(milliseconds: -999),
      );
      expect(duration.isZero, isTrue);
      expect(duration.isNegative, isFalse);
    });
  });

  group('totalDays', () {
    test('is exact between dates', () {
      final start = DateTime.utc(2026, 2);
      final february = CalendarDuration.between(start, DateTime.utc(2026, 3));
      expect(february.months, 1);
      expect(february.totalDays, 28);
    });

    test('uses the average month for a custom duration', () {
      expect(const CalendarDuration(months: 1).totalDays, 30);
      expect(const CalendarDuration(years: 1).totalDays, 365);
      expect(const CalendarDuration(years: 400).totalDays, 146097);
      expect(const CalendarDuration(weeks: 2, days: 11).totalDays, 25);
    });
  });

  group('compressedAt', () {
    final dated = CalendarDuration.between(
      DateTime.utc(2024),
      DateTime.utc(2026, 4, 8, 6, 30, 15),
    );
    const custom = CalendarDuration(
      years: 2,
      months: 3,
      weeks: 1,
      hours: 6,
      minutes: 30,
      seconds: 15,
    );
    const seconds = ((828 * 24 + 6) * 60 + 30) * 60 + 15;
    const expected = {
      DurationUnit.year: [0, 27, 1, 0, 6, 30, 15],
      DurationUnit.month: [0, 0, 118, 2, 6, 30, 15],
      DurationUnit.week: [0, 0, 0, 828, 6, 30, 15],
      DurationUnit.day: [0, 0, 0, 0, 828 * 24 + 6, 30, 15],
      DurationUnit.hour: [0, 0, 0, 0, 0, seconds ~/ 60, 15],
      DurationUnit.minute: [0, 0, 0, 0, 0, 0, seconds],
    };

    for (final MapEntry(key: unit, value: units) in expected.entries) {
      test('${unit.name} counts it in the next smaller unit', () {
        expect(unitsOf(dated.compressedAt(unit)), units);
        expect(unitsOf(custom.compressedAt(unit)), units);
      });

      test('${unit.name} keeps the direction', () {
        const negative = CalendarDuration(years: 1, isNegative: true);
        expect(negative.compressedAt(unit).isNegative, isTrue);
      });
    }

    test('second is rejected', () {
      expect(
        () => dated.compressedAt(DurationUnit.second),
        throwsArgumentError,
      );
    });

    test('twice gives the same as once at the smaller unit', () {
      final units = expected.keys.toList();
      for (final (index, larger) in units.indexed) {
        for (final smaller in units.skip(index)) {
          for (final duration in [dated, custom]) {
            expect(
              duration.compressedAt(larger).compressedAt(smaller),
              duration.compressedAt(smaller),
              reason: '$larger then $smaller',
            );
          }
        }
      }
    });

    test('is exact for random dates', () {
      final random = math.Random(20261229);
      DateTime instant() => DateTime.utc(
        1600 + random.nextInt(900),
        1 + random.nextInt(12),
        1 + random.nextInt(31),
        random.nextInt(24),
        random.nextInt(60),
        random.nextInt(60),
      );

      for (var i = 0; i < 20000; i++) {
        final (start, end) = (instant(), instant());
        final gap = end.difference(start).abs();
        final duration = CalendarDuration.between(start, end);
        final reason = '$start to $end';

        final weeks = duration.compressedAt(DurationUnit.month);
        expect(weeks.weeks * 7 + weeks.days, gap.inDays, reason: reason);
        expect(
          duration.compressedAt(DurationUnit.minute).seconds,
          gap.inSeconds,
          reason: reason,
        );
      }
    });
  });

  test('withoutWeeks counts weeks as days', () {
    final duration = CalendarDuration.between(
      DateTime.utc(2024),
      DateTime.utc(2026, 3, 12),
    );
    expect(unitsOf(duration.withoutWeeks()), [2, 2, 0, 11, 0, 0, 0]);
    expect(duration.withoutWeeks().totalDays, duration.totalDays);
  });

  group('equality', () {
    test('holds for the same units and length', () {
      final threeDays = CalendarDuration.between(
        DateTime.utc(2026),
        DateTime.utc(2026, 1, 4),
      );
      expect(threeDays, const CalendarDuration(days: 3));
      expect(threeDays.hashCode, const CalendarDuration(days: 3).hashCode);
    });

    test('tells apart months of different lengths', () {
      final february = CalendarDuration.between(
        DateTime.utc(2026, 2),
        DateTime.utc(2026, 3),
      );
      final march = CalendarDuration.between(
        DateTime.utc(2026, 3),
        DateTime.utc(2026, 4),
      );
      expect(unitsOf(february), unitsOf(march));
      expect(february, isNot(march));
    });

    test('notices every unit and the direction', () {
      const all = [
        CalendarDuration(),
        CalendarDuration(years: 1),
        CalendarDuration(months: 1),
        CalendarDuration(weeks: 1),
        CalendarDuration(days: 1),
        CalendarDuration(hours: 1),
        CalendarDuration(minutes: 1),
        CalendarDuration(seconds: 1),
        CalendarDuration(seconds: 1, isNegative: true),
      ];
      expect(all.toSet(), hasLength(all.length));
    });
  });

  test('toString shows every unit and the sign', () {
    expect(
      const CalendarDuration(years: 2, days: 4, isNegative: true).toString(),
      'CalendarDuration(-2y 0mo 0w 4d 0h 0m 0s)',
    );
  });
}
