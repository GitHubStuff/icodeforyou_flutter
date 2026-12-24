// packages/datetime_delta/test/helpers/delta_helpers.dart

import 'dart:math' as math;

import 'package:datetime_delta/datetime_delta.dart' show DateTimeDelta;
import 'package:datetime_delta/src/helpers/datetime_difference.dart'
    show DateTimeDifference;
import 'package:ext_datetime/ext_datetime.dart' show DateTimeUnit;

/// The components of a delta, from years to microseconds.
typedef Counts = (int?, int?, int?, int?, int?, int?, int?, int?);

/// Builds a fully-populated [DateTimeDelta] (every unit non-null) so a whole
/// result can be asserted in one `expect`. Unspecified units default to zero.
DateTimeDelta allUnits({
  int years = 0,
  int months = 0,
  int days = 0,
  int hours = 0,
  int minutes = 0,
  int seconds = 0,
  int milliseconds = 0,
  int microseconds = 0,
  bool isFuture = true,
}) => DateTimeDelta(
  isFuture: isFuture,
  years: years,
  months: months,
  days: days,
  hours: hours,
  minutes: minutes,
  seconds: seconds,
  milliseconds: milliseconds,
  microseconds: microseconds,
);

/// Builds a [DateTimeDelta] from [counts].
DateTimeDelta fromCounts(Counts counts, {required bool isFuture}) {
  final (
    years,
    months,
    days,
    hours,
    minutes,
    seconds,
    milliseconds,
    microseconds,
  ) = counts;
  return DateTimeDelta(
    isFuture: isFuture,
    years: years,
    months: months,
    days: days,
    hours: hours,
    minutes: minutes,
    seconds: seconds,
    milliseconds: milliseconds,
    microseconds: microseconds,
  );
}

/// Computes the delta at full (microsecond) precision so every component is
/// visible, counted from [first].
DateTimeDelta full(
  DateTime start,
  DateTime end, {
  DateTimeUnit first = DateTimeUnit.year,
}) => DateTimeDifference.delta(
  startTime: start,
  endTime: end,
  firstDateTimeUnit: first,
  precision: DateTimeUnit.usec,
);

/// Reads the component of [delta] that corresponds to [unit].
int? fieldOf(DateTimeDelta delta, DateTimeUnit unit) => switch (unit) {
  DateTimeUnit.year => delta.years,
  DateTimeUnit.month => delta.months,
  DateTimeUnit.day => delta.days,
  DateTimeUnit.hour => delta.hours,
  DateTimeUnit.minute => delta.minutes,
  DateTimeUnit.second => delta.seconds,
  DateTimeUnit.msec => delta.milliseconds,
  DateTimeUnit.usec => delta.microseconds,
};

/// [instant] moved by [months], rolling over when the month is too short.
DateTime addMonths(DateTime instant, int months) => DateTime.utc(
  instant.year,
  instant.month + months,
  instant.day,
  instant.hour,
  instant.minute,
  instant.second,
  instant.millisecond,
  instant.microsecond,
);

/// What [full] should return, worked out in a different way.
///
/// The code under test subtracts field by field and borrows. This instead
/// tries one month after another until the next would pass [end], then splits
/// the [Duration] that is left. [start] must not be after [end].
DateTimeDelta reference(
  DateTime start,
  DateTime end, {
  DateTimeUnit first = DateTimeUnit.year,
}) {
  final countsMonths =
      first == DateTimeUnit.year || first == DateTimeUnit.month;
  var months = 0;
  if (countsMonths) {
    // No month is longer than 31 days, so this never starts too far on.
    months = math.max(0, end.difference(start).inDays ~/ 31 - 1);
    while (!addMonths(start, months + 1).isAfter(end)) {
      months++;
    }
  }

  var rest = end.difference(addMonths(start, months));
  int? take(DateTimeUnit unit, Duration size) {
    if (unit.index < first.index) return null;
    final count = rest.inMicroseconds ~/ size.inMicroseconds;
    rest -= size * count;
    return count;
  }

  final countsYears = first == DateTimeUnit.year;
  return DateTimeDelta(
    isFuture: true,
    years: countsYears ? months ~/ 12 : null,
    months: countsMonths ? (countsYears ? months % 12 : months) : null,
    days: take(DateTimeUnit.day, const Duration(days: 1)),
    hours: take(DateTimeUnit.hour, const Duration(hours: 1)),
    minutes: take(DateTimeUnit.minute, const Duration(minutes: 1)),
    seconds: take(DateTimeUnit.second, const Duration(seconds: 1)),
    milliseconds: take(DateTimeUnit.msec, const Duration(milliseconds: 1)),
    microseconds: take(DateTimeUnit.usec, const Duration(microseconds: 1)),
  );
}
