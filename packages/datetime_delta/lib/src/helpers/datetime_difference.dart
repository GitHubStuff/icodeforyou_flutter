// packages/datetime_delta/lib/src/helpers/datetime_difference.dart

import 'package:datetime_delta/datetime_delta.dart' show DateTimeDelta;
import 'package:ext_datetime/ext_datetime.dart' show DateTimeUnit;

/// Computes the calendar-aware difference between two UTC [DateTime]s as a
/// [DateTimeDelta].
///
/// Unlike [DateTime.difference], which yields a flat [Duration], this class
/// decomposes the gap into human-readable calendar components — years,
/// months, days, hours, minutes, seconds, milliseconds, and microseconds —
/// the way a person would describe it ("2 years, 3 months, 4 days ago").
///
/// ## Usage
///
/// ```dart
/// final delta = DateTimeDifference.delta(
///   startTime: DateTime.utc(2024, 1, 15, 10, 30),
///   endTime: DateTime.utc(2026, 3, 20, 8, 15),
/// );
/// // delta.years == 2, delta.months == 2, delta.days == 4,
/// // delta.hours == 21, delta.minutes == 45, delta.seconds == 0
/// ```
///
/// ## Calendar rule
///
/// A month has passed when the same day and time of a later month is
/// reached. When that month has no such day, the date rolls over into the
/// following month, exactly as the [DateTime.utc] constructor does: one month
/// after 31 January 2026 is "31 February", which is 3 March.
///
/// The years and months are the most that fit, and everything finer is the
/// exact time left over. Adding the components to the start, years and months
/// first, therefore always gives the end again.
///
/// It follows that a year after 29 February is 1 March in a common year and
/// 29 February in a leap year.
///
/// ## UTC requirement
///
/// Both inputs **must** be UTC. Local-zone instants are rejected with an
/// [ArgumentError] because daylight-saving transitions would make the
/// component arithmetic ambiguous. Convert with [DateTime.toUtc] first.
///
/// This class is a static namespace and cannot be instantiated.
class DateTimeDifference {
  /// Private constructor: this class exposes only static members.
  DateTimeDifference._(); // coverage:ignore-line

  /// How many of each unit make up one of the next coarser unit.
  ///
  /// Ordered coarsest to finest. Holds only the units whose size never varies,
  /// so not the day, because months differ in length.
  static const Map<DateTimeUnit, int> _perCoarserUnit = {
    DateTimeUnit.hour: Duration.hoursPerDay,
    DateTimeUnit.minute: Duration.minutesPerHour,
    DateTimeUnit.second: Duration.secondsPerMinute,
    DateTimeUnit.msec: Duration.millisecondsPerSecond,
    DateTimeUnit.usec: Duration.microsecondsPerMillisecond,
  };

  /// Returns the calendar difference between [startTime] and [endTime] as a
  /// [DateTimeDelta].
  ///
  /// ### Parameters
  ///
  /// * [startTime] — the reference instant. Must be UTC.
  /// * [endTime] — the instant to compare against. Defaults to
  ///   `DateTime.now().toUtc()` when omitted. Must be UTC when supplied.
  /// * [firstDateTimeUnit] — the coarsest unit to report. The whole
  ///   difference is counted from this unit down, so nothing is lost: two
  ///   years counted from [DateTimeUnit.month] are 24 months. The fields of
  ///   coarser units are `null`. Defaults to [DateTimeUnit.year].
  /// * [precision] — the finest unit to report. Units finer than this are
  ///   either zeroed or omitted, depending on [truncate]. Defaults to
  ///   [DateTimeUnit.second].
  /// * [truncate] — controls what happens to units finer than [precision].
  ///   When `true` (the default) they are reported as `0`; when `false` they
  ///   are reported as `null`. The reported units are rounded down either
  ///   way.
  ///
  /// ### Direction
  ///
  /// The returned [DateTimeDelta.isFuture] is `true` when [endTime] is at or
  /// after [startTime], and `false` when [endTime] precedes it. The component
  /// magnitudes are always non-negative; direction is carried solely by
  /// [DateTimeDelta.isFuture]. Swapping the two instants changes nothing else.
  ///
  /// ### Errors
  ///
  /// Throws [ArgumentError] when:
  ///
  /// * [startTime] is not UTC.
  /// * [endTime] is supplied and is not UTC.
  /// * [firstDateTimeUnit] is finer than [precision] — e.g. asking for
  ///   `firstDateTimeUnit: DateTimeUnit.minute` with
  ///   `precision: DateTimeUnit.hour` would leave nothing to report.
  /// * The difference has more [DateTimeUnit.usec] than an [int] can hold.
  ///   That takes over 292,000 years counted from [DateTimeUnit.usec].
  ///
  /// On the web an [int] is exact only up to 2^53, which is reached after 285
  /// years counted from [DateTimeUnit.usec].
  ///
  /// ### Example
  ///
  /// ```dart
  /// // Report days and finer, down to minutes, omitting seconds.
  /// final delta = DateTimeDifference.delta(
  ///   startTime: DateTime.utc(2024, 1, 15, 10, 30),
  ///   endTime: DateTime.utc(2026, 3, 20, 8, 15, 42),
  ///   firstDateTimeUnit: DateTimeUnit.day,
  ///   precision: DateTimeUnit.minute,
  ///   truncate: false,
  /// );
  /// // delta.years == null, delta.months == null,
  /// // delta.days == 794, delta.hours == 21, delta.minutes == 45,
  /// // delta.seconds == null
  /// ```
  static DateTimeDelta delta({
    required DateTime startTime,
    DateTime? endTime,
    DateTimeUnit firstDateTimeUnit = DateTimeUnit.year,
    DateTimeUnit precision = DateTimeUnit.second,
    bool truncate = true,
  }) {
    final resolvedEnd = endTime ?? DateTime.now().toUtc();

    if (!startTime.isUtc) {
      throw ArgumentError(
        'startTime must be UTC. Use startTime.toUtc(). '
        'Current timezone offset: ${startTime.timeZoneOffset}',
      );
    }

    if (!resolvedEnd.isUtc) {
      throw ArgumentError(
        'endTime must be UTC. Use endTime.toUtc(). '
        'Current timezone offset: ${resolvedEnd.timeZoneOffset}',
      );
    }

    if (firstDateTimeUnit.index > precision.index) {
      throw ArgumentError(
        'firstDateTimeUnit ($firstDateTimeUnit) cannot be smaller than '
        'precision ($precision). Either set precision to $firstDateTimeUnit '
        'or set firstDateTimeUnit to $precision or larger.',
      );
    }

    final isFuture = !resolvedEnd.isBefore(startTime);
    final (earlier, later) = isFuture
        ? (startTime, resolvedEnd)
        : (resolvedEnd, startTime);

    return _applyWindow(
      _countUnits(earlier, later, firstUnit: firstDateTimeUnit),
      firstDateTimeUnit: firstDateTimeUnit,
      precision: precision,
      isFuture: isFuture,
      truncate: truncate,
    );
  }

  /// Counts the time from [start] to [end] in [firstUnit] and every finer
  /// unit.
  ///
  /// [start] must not be after [end]; [delta] guarantees this by reordering
  /// its inputs before calling here.
  ///
  /// The dates and the times of day are subtracted separately. When [end]'s
  /// time of day is the earlier one, the last day is incomplete, so one day is
  /// borrowed from the date difference to keep the time difference positive.
  ///
  /// Returns one entry per [DateTimeUnit]. The entries for units coarser than
  /// [firstUnit] are meaningless; [_applyWindow] leaves them out.
  static Map<DateTimeUnit, int> _countUnits(
    DateTime start,
    DateTime end, {
    required DateTimeUnit firstUnit,
  }) {
    final timeDifference = _timeOfDay(end) - _timeOfDay(start);
    final borrowedDays = timeDifference.isNegative ? 1 : 0;
    final time = timeDifference + Duration(days: borrowedDays);

    final countsMonths = firstUnit.index <= DateTimeUnit.month.index;
    final (months, days) = countsMonths
        ? _monthsAndDays(start, end, borrowedDays: borrowedDays)
        : (0, _dayNumber(end) - _dayNumber(start) - borrowedDays);

    final countsYears = firstUnit == DateTimeUnit.year;
    final counts = {
      DateTimeUnit.year: countsYears ? months ~/ DateTime.monthsPerYear : 0,
      DateTimeUnit.month: countsYears
          ? months % DateTime.monthsPerYear
          : months,
      DateTimeUnit.day: days,
      DateTimeUnit.hour: time.inHours,
      DateTimeUnit.minute: time.inMinutes % Duration.minutesPerHour,
      DateTimeUnit.second: time.inSeconds % Duration.secondsPerMinute,
      DateTimeUnit.msec: time.inMilliseconds % Duration.millisecondsPerSecond,
      DateTimeUnit.usec:
          time.inMicroseconds % Duration.microsecondsPerMillisecond,
    };

    _carryDown(counts, to: firstUnit);
    return counts;
  }

  /// Converts the counts of units coarser than [to] into [to] itself.
  ///
  /// Works one step at a time, days into hours and hours into minutes, and
  /// stops at [to]. Does nothing when [to] is the day or coarser, because
  /// [_countUnits] already counts those from the calendar.
  static void _carryDown(
    Map<DateTimeUnit, int> counts, {
    required DateTimeUnit to,
  }) {
    for (final MapEntry(key: unit, value: size) in _perCoarserUnit.entries) {
      if (unit.index > to.index) return;
      final coarser = counts[DateTimeUnit.values[unit.index - 1]]!;
      final total = coarser * size + counts[unit]!;
      // An int that overflows wraps around, and no longer divides back.
      if (total ~/ size != coarser) {
        throw ArgumentError(
          'The difference is too long to count in $to. '
          'Use a coarser firstDateTimeUnit.',
        );
      }
      counts[unit] = total;
    }
  }

  /// The whole months from [start] to [end], and the whole days left over.
  ///
  /// The months and days are subtracted field by field. While the days are
  /// negative, one month is given back and replaced by its days: first the
  /// month before [end]'s, then the one before that. A single month is not
  /// always enough. From 31 January 23:00 to 1 March the shortfall is 31 days,
  /// which February alone cannot cover.
  static (int months, int days) _monthsAndDays(
    DateTime start,
    DateTime end, {
    required int borrowedDays,
  }) {
    var months =
        (end.year - start.year) * DateTime.monthsPerYear +
        end.month -
        start.month;
    var days = end.day - start.day - borrowedDays;

    for (var month = end.month; days < 0; month--) {
      months--;
      // Day 0 is the last day of the month before.
      days += DateTime.utc(end.year, month, 0).day;
    }

    return (months, days);
  }

  /// The number of days from 1 January 1970 to the date of [instant].
  ///
  /// Midnight UTC is always a whole number of days from the epoch, so the
  /// division is exact. Milliseconds are used instead of [DateTime.difference]
  /// because a [Duration] overflows before [DateTime] runs out of dates.
  static int _dayNumber(DateTime instant) =>
      DateTime.utc(
        instant.year,
        instant.month,
        instant.day,
      ).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;

  /// The time since midnight at [instant].
  static Duration _timeOfDay(DateTime instant) => Duration(
    hours: instant.hour,
    minutes: instant.minute,
    seconds: instant.second,
    milliseconds: instant.millisecond,
    microseconds: instant.microsecond,
  );

  /// Projects the [counts] from [_countUnits] onto a [DateTimeDelta], keeping
  /// only the units the caller asked for.
  ///
  /// For each [DateTimeUnit] the value is resolved as follows:
  ///
  /// * Units coarser than [firstDateTimeUnit] are **omitted** (`null`).
  /// * Units finer than [precision] are **zeroed** when [truncate] is `true`,
  ///   or **omitted** (`null`) when it is `false`.
  /// * Every other unit carries its value from [counts].
  ///
  /// Coarseness is compared via [DateTimeUnit.index], which is declared
  /// coarsest-to-finest.
  static DateTimeDelta _applyWindow(
    Map<DateTimeUnit, int> counts, {
    required DateTimeUnit firstDateTimeUnit,
    required DateTimeUnit precision,
    required bool isFuture,
    required bool truncate,
  }) {
    int? valueOf(DateTimeUnit unit) {
      if (unit.index < firstDateTimeUnit.index) return null;
      if (unit.index > precision.index) return truncate ? 0 : null;
      return counts[unit];
    }

    return DateTimeDelta(
      years: valueOf(DateTimeUnit.year),
      months: valueOf(DateTimeUnit.month),
      days: valueOf(DateTimeUnit.day),
      hours: valueOf(DateTimeUnit.hour),
      minutes: valueOf(DateTimeUnit.minute),
      seconds: valueOf(DateTimeUnit.second),
      milliseconds: valueOf(DateTimeUnit.msec),
      microseconds: valueOf(DateTimeUnit.usec),
      isFuture: isFuture,
    );
  }
}
