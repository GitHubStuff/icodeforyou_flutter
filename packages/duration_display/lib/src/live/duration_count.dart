// packages/duration_display/lib/src/live/duration_count.dart

import 'package:duration_display/src/model/calendar_duration.dart';

/// Counts on, or down, from a duration as time passes.
///
/// A duration has no dates, so the lengths of its months are those of a period
/// that begins on the first day of the month of [startedAt].
final class DurationCount {
  /// Creates a count that reads [value] at [startedAt].
  new({required this.value, required this.startedAt, this.countDown = false})
    : _origin = DateTime.utc(startedAt.year, startedAt.month);

  /// Where the count starts.
  final CalendarDuration value;

  /// When the count starts.
  final DateTime startedAt;

  /// Whether time is taken off instead of added.
  final bool countDown;

  /// The first day of a month, so that adding months never skips a short one.
  final DateTime _origin;

  /// The count at [now], rounded toward zero to whole seconds.
  CalendarDuration at(DateTime now) {
    final passed = now.difference(startedAt);
    final total = countDown ? _length - passed : _length + passed;
    final far = _origin.add(total.abs());
    return total.isNegative
        ? CalendarDuration.between(far, _origin)
        : CalendarDuration.between(_origin, far);
  }

  late final Duration _length = _measure();

  Duration _measure() {
    final length = DateTime.utc(
      _origin.year + value.years,
      _origin.month + value.months,
      _origin.day + value.weeks * DateTime.daysPerWeek + value.days,
      value.hours,
      value.minutes,
      value.seconds,
    ).difference(_origin);
    return value.isNegative ? -length : length;
  }
}
