// packages/ext_datetime/lib/src/ext_datetime.dart

import 'package:ext_datetime/ext_datetime.dart' show DateTimeUnit;
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart' show DateFormat;

/// Extension on [DateTime] providing uniqueness guarantees, formatting,
/// and precision truncation utilities.
extension ExtDateTime on DateTime {
  static int _lastMicroseconds = 0;

  /// String pattern for dates displayed (Convenience String)
  static const String uiPattern = 'EEE dd-MMM-yyyy h:mm:ss a';

  // static const String uiDate = 'EEE dd-MMM-yyyy';
  // static const String uiTime = 'h:mm:ss a';
  // static const String fatPattern = 'yyyy-MMM-dd HH:mm:ss';
  // static const String thinPattern = 'HH:mm:ss';

  /// Returns a [DateTime] guaranteed to be unique across successive calls.
  ///
  /// [now] returns the current time and is injectable so the method can be
  /// driven by a fake clock in tests; it defaults to [DateTime.now].
  static DateTime unique({
    DateTime Function() now = DateTime.now,
  }) {
    var currentMicros = now().microsecondsSinceEpoch;
    if (currentMicros <= _lastMicroseconds) {
      currentMicros = _lastMicroseconds + 1;
    }
    _lastMicroseconds = currentMicros;
    return DateTime.fromMicrosecondsSinceEpoch(currentMicros);
  }

  /// Resets all static state to defaults. Intended for use in tests only.
  @visibleForTesting
  static void reset() => _lastMicroseconds = 0;

  /// Formats this [DateTime].
  ///
  /// With no argument the [uiPattern] is used. Passing [formatString] formats
  /// with that pattern instead. A [DateFormat] is built on every call.
  String toDisplay([String? formatString]) =>
      DateFormat(formatString ?? uiPattern).format(this);

  /// Whether [year] falls on a Gregorian leap year.
  bool get isLeapYear => year % 4 == 0 && (year % 100 != 0 || year % 400 == 0);

  /// Returns `true` when the absolute distance between `this` and [other]
  /// is less than or equal to [tolerance].
  ///
  /// The check is symmetric: `a.isWithin(b, tolerance: t)` yields the same
  /// result as `b.isWithin(a, tolerance: t)`. Both instants are compared on
  /// the absolute timeline, so mixing UTC and local [DateTime]s is safe.
  ///
  /// Throws an [ArgumentError] when [tolerance] is negative.
  bool isWithin(
    DateTime other, {
    Duration tolerance = const Duration(
      microseconds: 250,
    ),
  }) {
    if (tolerance.isNegative) {
      throw ArgumentError.value(
        tolerance,
        'tolerance',
        'must be zero or positive',
      );
    }

    final distance = difference(other).abs();

    return distance <= tolerance;
  }

  /// Returns the number of microseconds from this [DateTime] until the start
  /// of the next [unit] boundary.
  ///
  /// "Next" means the first instant at which the requested [unit] rolls over:
  /// `DateTimeUnit.second` counts to the upcoming `.000000` of the next
  /// second, `DateTimeUnit.hour` to the top of next hour, `DateTimeUnit.day`
  /// to the next midnight in this instant's zone, and so on. All finer units
  /// are treated as zero, so the result is always strictly greater than zero —
  /// an instant already sitting exactly on a boundary reports one full unit,
  /// never `0`.
  ///
  /// Year, month, and day boundaries are built with the calendar constructor
  /// and the elapsed span is measured with [DateTime.difference], so leap
  /// years, month lengths, and the length of a daylight-saving day are all
  /// handled by [DateTime] itself. UTC vs. local is preserved from `this`.
  ///
  /// Hour and finer boundaries are fixed-length, so they are computed from
  /// this instant's own clock fields instead. Rebuilding a local instant
  /// through the calendar constructor is not safe for them: in the repeated
  /// hour of a daylight-saving fall-back two different instants share the
  /// same fields, and the constructor can only ever return one of them.
  int next(DateTimeUnit unit) => switch (unit) {
    DateTimeUnit.year => _until(_make(year + 1)),
    DateTimeUnit.month => _until(_make(year, month + 1)),
    DateTimeUnit.day => _until(_make(year, month, day + 1)),
    DateTimeUnit.hour => Duration.microsecondsPerHour - _intoHour,
    DateTimeUnit.minute => Duration.microsecondsPerMinute - _intoMinute,
    DateTimeUnit.second => Duration.microsecondsPerSecond - _intoSecond,
    DateTimeUnit.msec => Duration.microsecondsPerMillisecond - microsecond,
    DateTimeUnit.usec => 1,
  };

  /// Repeatedly waits until the next [dateTimeUnit] boundary and runs [task].
  ///
  /// [task] runs on each boundary; returning `false` stops the loop. The wait
  /// is recomputed from the live clock after every tick, so scheduler slop in
  /// one cycle never accumulates into the next. The first tick aligns to `this`
  /// — call on `DateTime.now()` (or a fresh instant) so the opening delay lands
  /// on a real boundary.
  ///
  /// Returns the time basis of the final tick: the instant whose boundary the
  /// loop was waiting on when [task] returned `false`.
  Future<DateTime> repeatEvery(
    DateTimeUnit dateTimeUnit,
    bool Function() task,
  ) async {
    var current = this;
    while (true) {
      await Future<void>.delayed(
        Duration(microseconds: current.next(dateTimeUnit)),
      );
      if (!task()) return current;
      current = isUtc ? DateTime.now().toUtc() : DateTime.now();
    }
  }

  /// Returns a formatted timestamp string in `HH:mm:ss` format, with
  /// `.SSS` appended when [showMilliseconds] is `true`.
  String timeStamp({bool showMilliseconds = false}) {
    final ms = showMilliseconds
        ? '.${millisecond.toString().padLeft(3, '0')}'
        : '';
    return '${hour.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')}:'
        '${second.toString().padLeft(2, '0')}'
        '$ms';
  }

  /// Truncates this [DateTime] to the precision of [atDateTimeUnit].
  ///
  /// All units finer than [atDateTimeUnit] are zeroed (or set to their
  /// minimum valid value). Preserves UTC vs. local time.
  ///
  /// Year, month, and day precision rebuild the instant with the calendar
  /// constructor. Hour and finer precision instead step back by the time
  /// already elapsed inside the unit, for the same reason given on [next]:
  /// the calendar constructor cannot tell apart the two passes through the
  /// repeated hour of a daylight-saving fall-back.
  DateTime truncate({DateTimeUnit atDateTimeUnit = DateTimeUnit.second}) =>
      switch (atDateTimeUnit) {
        DateTimeUnit.year => _make(year),
        DateTimeUnit.month => _make(year, month),
        DateTimeUnit.day => _make(year, month, day),
        DateTimeUnit.hour => _rewind(_intoHour),
        DateTimeUnit.minute => _rewind(_intoMinute),
        DateTimeUnit.second => _rewind(_intoSecond),
        DateTimeUnit.msec => _rewind(microsecond),
        DateTimeUnit.usec => this,
      };

  /// The calendar constructor matching this instant's zone.
  DateTime Function(
    int year, [
    int month,
    int day,
    int hour,
    int minute,
    int second,
    int millisecond,
    int microsecond,
  ])
  get _make => isUtc ? DateTime.utc : DateTime.new;

  /// Microseconds elapsed since the start of the current second.
  int get _intoSecond =>
      millisecond * Duration.microsecondsPerMillisecond + microsecond;

  /// Microseconds elapsed since the start of the current minute.
  int get _intoMinute => second * Duration.microsecondsPerSecond + _intoSecond;

  /// Microseconds elapsed since the top of the current hour.
  int get _intoHour => minute * Duration.microsecondsPerMinute + _intoMinute;

  /// Microseconds from this instant until [boundary].
  int _until(DateTime boundary) => boundary.difference(this).inMicroseconds;

  /// This instant moved [microseconds] earlier on the absolute timeline,
  /// keeping its UTC/local zone.
  DateTime _rewind(int microseconds) =>
      subtract(Duration(microseconds: microseconds));
}
