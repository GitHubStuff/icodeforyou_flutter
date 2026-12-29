// packages/duration_display/test/src/live/duration_count_test.dart

import 'package:duration_display/duration_display.dart';
import 'package:duration_display/src/live/duration_count.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final startedAt = DateTime.utc(2026, 1, 31, 23, 59);

  String count(
    CalendarDuration value, {
    Duration after = Duration.zero,
    bool countDown = false,
  }) => DurationCount(
    value: value,
    startedAt: startedAt,
    countDown: countDown,
  ).at(startedAt.add(after)).toString();

  test('starts at exactly the given duration in every month', () {
    for (var month = 1; month <= 12; month++) {
      for (var months = 0; months < 12; months++) {
        for (final isNegative in [false, true]) {
          final value = CalendarDuration(
            years: 2,
            months: months,
            weeks: 3,
            days: 6,
            hours: 23,
            minutes: 59,
            seconds: 59,
            isNegative: isNegative,
          );
          final now = DateTime(2026, month, 28, 12);
          final result = DurationCount(value: value, startedAt: now).at(now);
          expect(result.toString(), value.toString());
        }
      }
    }
  });

  test('carries full units over', () {
    expect(
      count(const CalendarDuration(minutes: 90)),
      'CalendarDuration(0y 0mo 0w 0d 1h 30m 0s)',
    );
    expect(
      count(
        const CalendarDuration(years: 1, months: 11, weeks: 4, days: 1),
        after: const Duration(days: 2),
      ),
      'CalendarDuration(2y 0mo 0w 0d 0h 0m 0s)',
    );
  });

  test('counts down through zero', () {
    const value = CalendarDuration(minutes: 5);
    expect(
      count(value, countDown: true, after: const Duration(seconds: 1)),
      'CalendarDuration(0y 0mo 0w 0d 0h 4m 59s)',
    );
    expect(
      count(value, countDown: true, after: const Duration(minutes: 6)),
      'CalendarDuration(-0y 0mo 0w 0d 0h 1m 0s)',
    );
  });

  test('counts a negative duration up through zero', () {
    const value = CalendarDuration(seconds: 10, isNegative: true);
    expect(
      count(value, after: const Duration(seconds: 3)),
      'CalendarDuration(-0y 0mo 0w 0d 0h 0m 7s)',
    );
    expect(
      count(value, after: const Duration(seconds: 12)),
      'CalendarDuration(0y 0mo 0w 0d 0h 0m 2s)',
    );
  });
}
