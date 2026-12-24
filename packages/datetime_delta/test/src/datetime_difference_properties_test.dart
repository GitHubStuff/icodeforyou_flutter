// packages/datetime_delta/test/src/datetime_difference_properties_test.dart
//
// Rules that hold for every pair of instants, checked over many of them. The
// loops compare first and only call fail() on a mismatch, because an expect()
// per pair would make them far slower.

import 'dart:math' as math;

import 'package:datetime_delta/datetime_delta.dart' show DateTimeDelta;
import 'package:datetime_delta/src/helpers/datetime_difference.dart'
    show DateTimeDifference;
import 'package:ext_datetime/ext_datetime.dart' show DateTimeUnit;
import 'package:flutter_test/flutter_test.dart';

import '../helpers/delta_helpers.dart';

void main() {
  /// How far past the start each window looks: over a year, so that every
  /// start also meets its next anniversary.
  const reach = 430;

  /// A common year, a leap year and both kinds of century.
  const years = [1900, 2000, 2023, 2024, 2100];

  /// Calls [body] with every start day from December before [year] to the end
  /// of March after it, and every end up to [reach] days later. Each pair of
  /// days is used with the end's time of day before, at and after the start's.
  void forEachPairAround(
    int year,
    void Function(DateTime start, DateTime end) body,
  ) {
    final firstStart = DateTime.utc(year - 1, 12);
    final lastStart = DateTime.utc(year + 1, 3, 31);
    for (
      var date = firstStart;
      !date.isAfter(lastStart);
      date = date.add(const Duration(days: 1))
    ) {
      final start = date.add(const Duration(hours: 12));
      for (var days = 0; days <= reach; days++) {
        final end = start.add(Duration(days: days));
        if (days > 0)
          body(start, end.subtract(const Duration(microseconds: 1)));
        body(start, end);
        body(start, end.add(const Duration(microseconds: 1)));
      }
    }
  }

  void expectSame(DateTimeDelta actual, DateTimeDelta expected, String reason) {
    if (actual != expected) fail('$reason: got $actual, expected $expected');
  }

  /// Pairs across several centuries, down to the microsecond. The seed is
  /// fixed, so every run checks the same ones.
  List<(DateTime, DateTime)> randomPairs() {
    final random = math.Random(20240229);
    DateTime instant() => DateTime.utc(
      1583 + random.nextInt(900),
      1 + random.nextInt(12),
      1 + random.nextInt(31),
      random.nextInt(24),
      random.nextInt(60),
      random.nextInt(60),
      random.nextInt(1000),
      random.nextInt(1000),
    );

    return List.generate(20000, (_) {
      final (a, b) = (instant(), instant());
      return a.isAfter(b) ? (b, a) : (a, b);
    });
  }

  group('agrees with the reference calculation', () {
    for (final year in years) {
      for (final first in [
        DateTimeUnit.year,
        DateTimeUnit.month,
        DateTimeUnit.day,
      ]) {
        test('for every pair of days around $year, from ${first.name}', () {
          forEachPairAround(year, (start, end) {
            expectSame(
              full(start, end, first: first),
              reference(start, end, first: first),
              '$start to $end',
            );
          });
        });
      }
    }

    for (final first in DateTimeUnit.values) {
      test('for random instants, from ${first.name}', () {
        for (final (start, end) in randomPairs()) {
          expectSame(
            full(start, end, first: first),
            reference(start, end, first: first),
            '$start to $end',
          );
        }
      });
    }
  });

  group('adding the components to the start gives the end', () {
    DateTime rebuild(DateTime start, DateTimeDelta delta) =>
        addMonths(start, (delta.years ?? 0) * 12 + (delta.months ?? 0)).add(
          Duration(
            days: delta.days ?? 0,
            hours: delta.hours ?? 0,
            minutes: delta.minutes ?? 0,
            seconds: delta.seconds ?? 0,
            milliseconds: delta.milliseconds ?? 0,
            microseconds: delta.microseconds ?? 0,
          ),
        );

    for (final first in DateTimeUnit.values) {
      test('from ${first.name}', () {
        for (final (start, end) in randomPairs()) {
          final rebuilt = rebuild(start, full(start, end, first: first));
          if (rebuilt != end) fail('$start to $end rebuilt as $rebuilt');
        }
      });
    }
  });

  group('counting', () {
    test('never goes backwards as the end moves on', () {
      for (final year in years) {
        // One day at a time, over four years from each day around February.
        for (var day = 1; day <= 91; day++) {
          final start = DateTime.utc(year, 1, day);
          var previous = -1;
          for (var days = 0; days <= 1500; days++) {
            final delta = full(start, start.add(Duration(days: days)));
            // No remainder exceeds 30 days, so 31 keeps the order.
            final position =
                (delta.years! * 12 + delta.months!) * 31 + delta.days!;
            if (position <= previous) fail('$start plus $days days: $delta');
            previous = position;
          }
        }
      }
    });

    test('keeps every component inside its range', () {
      const limits = {
        DateTimeUnit.month: 11,
        DateTimeUnit.day: 30,
        DateTimeUnit.hour: 23,
        DateTimeUnit.minute: 59,
        DateTimeUnit.second: 59,
        DateTimeUnit.msec: 999,
        DateTimeUnit.usec: 999,
      };
      for (final (start, end) in randomPairs()) {
        final delta = full(start, end);
        for (final MapEntry(key: unit, value: limit) in limits.entries) {
          final value = fieldOf(delta, unit)!;
          if (value < 0 || value > limit) fail('$start to $end: $delta');
        }
      }
    });

    test('from months is years times twelve plus months', () {
      for (final (start, end) in randomPairs()) {
        final fromYear = full(start, end);
        final fromMonth = full(start, end, first: DateTimeUnit.month);
        if (fromMonth.months != fromYear.years! * 12 + fromYear.months! ||
            fromMonth.days != fromYear.days) {
          fail('$start to $end: $fromYear and $fromMonth');
        }
      }
    });

    test('is the same 400 years later, when the calendar repeats', () {
      for (final (start, end) in randomPairs()) {
        expectSame(
          full(addMonths(start, 4800), addMonths(end, 4800)),
          full(start, end),
          '$start to $end',
        );
      }
    });

    test('swapping the instants flips only the direction', () {
      for (final first in DateTimeUnit.values) {
        for (final (start, end) in randomPairs()) {
          final forwards = full(start, end, first: first);
          final backwards = full(end, start, first: first);
          if (!forwards.isFuture || backwards.isFuture) fail('$start to $end');
          for (final unit in DateTimeUnit.values) {
            if (fieldOf(forwards, unit) != fieldOf(backwards, unit))
              fail('$start to $end: $unit');
          }
        }
      }
    });
  });

  group('elapsed days', () {
    test('match Duration.inDays for every day of a 400-year cycle', () {
      final start = DateTime.utc(2000, 2, 29);
      for (var days = 0; days <= 146097; days++) {
        final delta = full(
          start,
          start.add(Duration(days: days)),
          first: DateTimeUnit.day,
        );
        if (delta.days != days || delta.hours != 0) fail('$days days: $delta');
      }
    });

    test('of each year match its leap-year rule for 800 years', () {
      for (var year = 1600; year < 2400; year++) {
        final isLeap = year % 4 == 0 && (year % 100 != 0 || year % 400 == 0);
        final delta = full(
          DateTime.utc(year),
          DateTime.utc(year + 1),
          first: DateTimeUnit.day,
        );
        expect(delta.days, isLeap ? 366 : 365, reason: '$year');
      }
    });

    test('of each February match its leap-year rule for 800 years', () {
      for (var year = 1600; year < 2400; year++) {
        final isLeap = year % 4 == 0 && (year % 100 != 0 || year % 400 == 0);
        final delta = full(
          DateTime.utc(year, 2),
          DateTime.utc(year, 3),
          first: DateTimeUnit.day,
        );
        expect(delta.days, isLeap ? 29 : 28, reason: '$year');
      }
    });
  });

  group('every window', () {
    final spans = {
      'a leap day anniversary': (
        DateTime.utc(2024, 2, 29),
        DateTime.utc(2025, 3),
      ),
      'just before it': (
        DateTime.utc(2024, 2, 29),
        DateTime.utc(2025, 2, 28, 23, 59, 59, 999, 999),
      ),
      'several years': (
        DateTime.utc(2024, 1, 15, 10, 30),
        DateTime.utc(2026, 3, 20, 8, 15, 42, 500, 250),
      ),
      'nothing': (DateTime.utc(2024, 2, 29), DateTime.utc(2024, 2, 29)),
    };

    for (final MapEntry(key: name, value: (start, end)) in spans.entries) {
      for (final truncate in [true, false]) {
        test('over $name, truncate $truncate', () {
          for (final first in DateTimeUnit.values) {
            final expected = reference(start, end, first: first);
            for (final precision in first.sublist()) {
              final delta = DateTimeDifference.delta(
                startTime: start,
                endTime: end,
                firstDateTimeUnit: first,
                precision: precision,
                truncate: truncate,
              );
              for (final unit in DateTimeUnit.values) {
                final isFiner = unit.index > precision.index;
                expect(
                  fieldOf(delta, unit),
                  isFiner ? (truncate ? 0 : null) : fieldOf(expected, unit),
                  reason: 'first=$first precision=$precision unit=$unit',
                );
              }
            }
          }
        });
      }
    }
  });
}
