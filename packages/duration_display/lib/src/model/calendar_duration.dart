// packages/duration_display/lib/src/model/calendar_duration.dart

import 'package:datetime_delta/datetime_delta.dart' show DateTimeDelta;
import 'package:duration_display/src/model/calendar_cycle.dart';
import 'package:duration_display/src/model/duration_unit.dart';
import 'package:flutter/foundation.dart' show immutable;

/// A length of time in years, months, weeks, days, hours, minutes and seconds.
///
/// Unlike [Duration], it can hold months and years, whose lengths vary.
///
/// The units are never negative. [isNegative] alone carries the direction.
@immutable
final class CalendarDuration {
  /// Creates a duration that holds exactly the given units.
  ///
  /// Nothing is carried over, so 90 minutes stay 90 minutes.
  ///
  /// A duration of zero is never negative, whatever [isNegative] says.
  const new({
    int years = 0,
    int months = 0,
    int weeks = 0,
    int days = 0,
    int hours = 0,
    int minutes = 0,
    int seconds = 0,
    bool isNegative = false,
  }) : this._(
         years: years,
         months: months,
         weeks: weeks,
         days: days,
         hours: hours,
         minutes: minutes,
         seconds: seconds,
         isNegative: isNegative,
       );

  const new _({
    required bool isNegative,
    this.years = 0,
    this.months = 0,
    this.weeks = 0,
    this.days = 0,
    this.hours = 0,
    this.minutes = 0,
    this.seconds = 0,
    this._exactDays,
  }) : assert(years >= 0, 'years must not be negative'),
       assert(months >= 0, 'months must not be negative'),
       assert(weeks >= 0, 'weeks must not be negative'),
       assert(days >= 0, 'days must not be negative'),
       assert(hours >= 0, 'hours must not be negative'),
       assert(minutes >= 0, 'minutes must not be negative'),
       assert(seconds >= 0, 'seconds must not be negative'),
       isNegative =
           isNegative &&
           years + months + weeks + days + hours + minutes + seconds > 0;

  /// The calendar time from [start] to [end], rounded down to whole seconds.
  ///
  /// It is negative when [end] is before [start].
  ///
  /// Two local times are compared by what the calendar and clock show, so
  /// local midnight on 1 January to local midnight on 1 March is always two
  /// months. If the clocks change in between, the hours can differ by one from
  /// the time that really passed. Pass UTC times when that matters.
  ///
  /// A month has passed when the same day and time of a later month is
  /// reached. A month without that day rolls over into the next one, so one
  /// month after 31 January 2026 is 3 March.
  ///
  /// Throws an [ArgumentError] if only one of the times is UTC. The times must
  /// be less than 292,000 years apart.
  factory between(DateTime start, DateTime end) {
    if (start.isUtc != end.isUtc) {
      throw ArgumentError('start and end must both be UTC or both be local.');
    }

    final startReading = _readingAsUtc(start);
    final endReading = _readingAsUtc(end);
    final delta = DateTimeDelta.delta(
      startTime: startReading,
      endTime: endReading,
    );
    final days = delta.days ?? 0;

    return CalendarDuration._(
      years: delta.years ?? 0,
      months: delta.months ?? 0,
      weeks: days ~/ DateTime.daysPerWeek,
      days: days % DateTime.daysPerWeek,
      hours: delta.hours ?? 0,
      minutes: delta.minutes ?? 0,
      seconds: delta.seconds ?? 0,
      isNegative: !delta.isFuture,
      exactDays: endReading.difference(startReading).abs().inDays,
    );
  }

  /// Creates a duration from a [Duration], rounded down to whole seconds.
  ///
  /// The largest unit is the week, because a [Duration] cannot say how long
  /// its months are.
  factory fromDuration(Duration duration) {
    final length = duration.abs();
    return CalendarDuration(
      weeks: length.inDays ~/ DateTime.daysPerWeek,
      days: length.inDays % DateTime.daysPerWeek,
      hours: length.inHours % Duration.hoursPerDay,
      minutes: length.inMinutes % Duration.minutesPerHour,
      seconds: length.inSeconds % Duration.secondsPerMinute,
      isNegative: duration.isNegative,
    );
  }

  /// The number of years.
  final int years;

  /// The number of months.
  final int months;

  /// The number of weeks.
  final int weeks;

  /// The number of days.
  final int days;

  /// The number of hours.
  final int hours;

  /// The number of minutes.
  final int minutes;

  /// The number of seconds.
  final int seconds;

  /// Whether the end is before the start.
  final bool isNegative;

  /// The days from years to days together, if the dates are known.
  final int? _exactDays;

  /// Whether every unit is zero.
  bool get isZero => DurationUnit.values.every((unit) => valueOf(unit) == 0);

  /// The years, months, weeks and days together, in whole days.
  ///
  /// This is exact for a duration made by [CalendarDuration.between].
  /// Otherwise a month counts as the calendar's average of 30.44 days, and the
  /// result is rounded down.
  int get totalDays =>
      _exactDays ??
      _totalMonths * daysPerCycle ~/ monthsPerCycle +
          weeks * DateTime.daysPerWeek +
          days;

  int get _totalMonths => years * DateTime.monthsPerYear + months;

  int get _totalHours => totalDays * Duration.hoursPerDay + hours;

  int get _totalMinutes => _totalHours * Duration.minutesPerHour + minutes;

  int get _totalSeconds => _totalMinutes * Duration.secondsPerMinute + seconds;

  /// The number held for [unit].
  int valueOf(DurationUnit unit) => switch (unit) {
    DurationUnit.year => years,
    DurationUnit.month => months,
    DurationUnit.week => weeks,
    DurationUnit.day => days,
    DurationUnit.hour => hours,
    DurationUnit.minute => minutes,
    DurationUnit.second => seconds,
  };

  /// This duration with [unit], and every larger unit, counted in the next
  /// smaller unit instead.
  ///
  /// From 1 January 2024 to 8 April 2026 is 2 years, 3 months and 1 week.
  /// Compressed at [DurationUnit.month] it is 118 weeks and 2 days.
  ///
  /// The result is as exact as [totalDays].
  ///
  /// Throws an [ArgumentError] for [DurationUnit.second], which has no smaller
  /// unit.
  CalendarDuration compressedAt(DurationUnit unit) => switch (unit) {
    DurationUnit.year => CalendarDuration._(
      months: _totalMonths,
      weeks: weeks,
      days: days,
      hours: hours,
      minutes: minutes,
      seconds: seconds,
      isNegative: isNegative,
      exactDays: _exactDays,
    ),
    DurationUnit.month => CalendarDuration(
      weeks: totalDays ~/ DateTime.daysPerWeek,
      days: totalDays % DateTime.daysPerWeek,
      hours: hours,
      minutes: minutes,
      seconds: seconds,
      isNegative: isNegative,
    ),
    DurationUnit.week => CalendarDuration(
      days: totalDays,
      hours: hours,
      minutes: minutes,
      seconds: seconds,
      isNegative: isNegative,
    ),
    DurationUnit.day => CalendarDuration(
      hours: _totalHours,
      minutes: minutes,
      seconds: seconds,
      isNegative: isNegative,
    ),
    DurationUnit.hour => CalendarDuration(
      minutes: _totalMinutes,
      seconds: seconds,
      isNegative: isNegative,
    ),
    DurationUnit.minute => CalendarDuration(
      seconds: _totalSeconds,
      isNegative: isNegative,
    ),
    DurationUnit.second => throw ArgumentError.value(
      unit,
      'unit',
      'Has no smaller unit to count in',
    ),
  };

  /// This duration with its weeks counted as days.
  CalendarDuration withoutWeeks() => CalendarDuration._(
    years: years,
    months: months,
    days: weeks * DateTime.daysPerWeek + days,
    hours: hours,
    minutes: minutes,
    seconds: seconds,
    isNegative: isNegative,
    exactDays: _exactDays,
  );

  /// The calendar date and clock time of [time], as if they were UTC.
  static DateTime _readingAsUtc(DateTime time) => DateTime.utc(
    time.year,
    time.month,
    time.day,
    time.hour,
    time.minute,
    time.second,
    time.millisecond,
    time.microsecond,
  );

  /// The units in full, for debugging.
  @override
  String toString() {
    final sign = isNegative ? '-' : '';
    return 'CalendarDuration($sign${years}y ${months}mo ${weeks}w ${days}d '
        '${hours}h ${minutes}m ${seconds}s)';
  }

  /// Whether [other] holds the same units and lasts as many days.
  ///
  /// One month from 1 February does not equal one month from 1 March, because
  /// they compress to different numbers of days.
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CalendarDuration &&
          years == other.years &&
          months == other.months &&
          weeks == other.weeks &&
          days == other.days &&
          hours == other.hours &&
          minutes == other.minutes &&
          seconds == other.seconds &&
          isNegative == other.isNegative &&
          totalDays == other.totalDays;

  @override
  int get hashCode => Object.hash(
    years,
    months,
    weeks,
    days,
    hours,
    minutes,
    seconds,
    isNegative,
    totalDays,
  );
}
