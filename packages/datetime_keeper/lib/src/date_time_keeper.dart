// packages/datetime_keeper/lib/src/date_time_keeper.dart

import 'package:datetime_keeper/src/time_source.dart';

/// A clock that reads like a [DateTime] and can tick at any [rate].
///
/// With no arguments it behaves like the device clock:
///
/// ```dart
/// final keeper = DateTimeKeeper();
/// keeper.now(); // The same as DateTime.now().
/// ```
///
/// Give it a reference time and a rate to run a different clock:
///
/// ```dart
/// final keeper = DateTimeKeeper(
///   reference: DateTime.utc(2027, 1, 1, 12),
///   rate: 2.0,
/// );
/// // 10 real seconds later:
/// keeper.toUtc(); // 2027-01-01 12:00:20.000Z
///
/// keeper.rate = -0.5; // Runs backwards at half speed from here.
/// // 10 real seconds later:
/// keeper.toUtc(); // 2027-01-01 12:00:15.000Z
/// ```
///
/// Every member reads the clock at the moment it is called. To use several
/// parts of the same moment, call [now] once and read them from the result.
class DateTimeKeeper {
  /// Creates a clock that reads [reference] now and ticks at [rate].
  ///
  /// The [reference] can be local or UTC. It is stored as UTC microseconds
  /// since the epoch. If omitted, it is the current time of [timeSource].
  ///
  /// The [timeSource] supplies the real time and is the device clock by
  /// default.
  ///
  /// Throws an [ArgumentError] if [rate] is NaN or infinite.
  new({
    DateTime? reference,
    double rate = 1.0,
    TimeSource timeSource = DateTime.now,
  }) : this._(timeSource, timeSource().microsecondsSinceEpoch, reference, rate);

  new _(
    this._timeSource,
    this._realMicroseconds,
    DateTime? reference,
    this._rate,
  ) : _referenceMicroseconds =
          reference?.microsecondsSinceEpoch ?? _realMicroseconds {
    _checkRate(_rate);
  }

  final TimeSource _timeSource;

  /// The real time at which this clock read [_referenceMicroseconds].
  int _realMicroseconds;

  /// What this clock read at [_realMicroseconds].
  int _referenceMicroseconds;

  double _rate;

  bool _isPaused = false;

  // Rate features.

  /// How many seconds this clock moves for each real second.
  ///
  /// 1.0 is normal speed, 2.0 is double speed, 0.0 stands still and -0.5
  /// runs backwards at half speed.
  ///
  /// Keeps its value while the clock is paused.
  double get rate => _rate;

  /// Changes the rate from this moment on, without a jump in time.
  ///
  /// While the clock is paused, the new rate takes effect on [resume].
  ///
  /// Throws an [ArgumentError] if the value is NaN or infinite.
  set rate(double value) {
    _checkRate(value);
    _holdReading();
    _rate = value;
  }

  /// Whether the clock is stopped by [pause].
  ///
  /// A [rate] of 0.0 also stands still but does not count as paused.
  bool get isPaused => _isPaused;

  /// Stops the clock at its current time.
  ///
  /// Does nothing if the clock is already paused.
  void pause() {
    if (_isPaused) return;
    _holdReading();
    _isPaused = true;
  }

  /// Continues from the time at which the clock was paused, at [rate].
  ///
  /// Does nothing if the clock is not paused.
  void resume() {
    if (!_isPaused) return;
    _holdReading();
    _isPaused = false;
  }

  /// Moves the clock to [time].
  ///
  /// The [rate] and [isPaused] stay as they are.
  void jumpTo(DateTime time) {
    _realMicroseconds = _readRealTime();
    _referenceMicroseconds = time.microsecondsSinceEpoch;
  }

  // Readings.

  /// The clock's current time as a local [DateTime].
  ///
  /// The result is a normal [DateTime], so it no longer changes.
  DateTime now() => DateTime.fromMicrosecondsSinceEpoch(_currentMicroseconds);

  /// The clock's current time in UTC.
  DateTime toUtc() => now().toUtc();

  /// The clock's current time in the local time zone, the same as [now].
  DateTime toLocal() => now();

  // Members that match DateTime. Each one acts on the result of now().
  // Only add() and subtract() also apply the rate.

  /// The current year.
  int get year => now().year;

  /// The current month, from 1 to 12.
  int get month => now().month;

  /// The current day of the month, from 1 to 31.
  int get day => now().day;

  /// The current hour of the day, from 0 to 23.
  int get hour => now().hour;

  /// The current minute, from 0 to 59.
  int get minute => now().minute;

  /// The current second, from 0 to 59.
  int get second => now().second;

  /// The current millisecond, from 0 to 999.
  int get millisecond => now().millisecond;

  /// The current microsecond, from 0 to 999.
  int get microsecond => now().microsecond;

  /// The current day of the week, from [DateTime.monday] to
  /// [DateTime.sunday].
  int get weekday => now().weekday;

  /// The current time in milliseconds since the epoch.
  int get millisecondsSinceEpoch => now().millisecondsSinceEpoch;

  /// The current time in microseconds since the epoch.
  int get microsecondsSinceEpoch => now().microsecondsSinceEpoch;

  /// Whether readings are in UTC. Always false, because [now] is local.
  bool get isUtc => now().isUtc;

  /// The name of the local time zone at the current time.
  String get timeZoneName => now().timeZoneName;

  /// The local time zone's difference from UTC at the current time.
  Duration get timeZoneOffset => now().timeZoneOffset;

  /// Whether the current time is before [other].
  bool isBefore(DateTime other) => now().isBefore(other);

  /// Whether the current time is after [other].
  bool isAfter(DateTime other) => now().isAfter(other);

  /// Whether the current time is the same moment as [other].
  bool isAtSameMomentAs(DateTime other) => now().isAtSameMomentAs(other);

  /// Compares the current time to [other], like [DateTime.compareTo].
  int compareTo(DateTime other) => now().compareTo(other);

  /// What this clock will read after [duration] of real time.
  ///
  /// The result is the current time plus [duration] times [rate]:
  ///
  /// ```dart
  /// // The rate is 2.0 and the clock reads 12:20.
  /// keeper.add(const Duration(hours: 1)); // 14:20
  /// keeper.now().add(const Duration(hours: 1)); // 13:20, not scaled
  /// ```
  ///
  /// A negative [rate] gives an earlier time. While the clock is paused or
  /// the [rate] is 0.0, the result is the current time.
  ///
  /// Does not move this clock. Use [jumpTo] for that.
  DateTime add(Duration duration) => now().add(duration * _currentRate);

  /// The current time minus [duration] times [rate].
  ///
  /// The opposite of [add], with the same scaling:
  ///
  /// ```dart
  /// // The rate is 2.0 and the clock reads 12:20.
  /// keeper.subtract(const Duration(hours: 1)); // 10:20
  /// keeper.now().subtract(const Duration(hours: 1)); // 11:20, not scaled
  /// ```
  ///
  /// Does not move this clock. Use [jumpTo] for that.
  DateTime subtract(Duration duration) =>
      now().subtract(duration * _currentRate);

  /// The current time minus [other], in this clock's time.
  ///
  /// The result is not scaled by [rate].
  Duration difference(DateTime other) => now().difference(other);

  /// The current time with the given parts replaced.
  ///
  /// Does not change this clock.
  DateTime copyWith({
    int? year,
    int? month,
    int? day,
    int? hour,
    int? minute,
    int? second,
    int? millisecond,
    int? microsecond,
    bool? isUtc,
  }) => now().copyWith(
    year: year,
    month: month,
    day: day,
    hour: hour,
    minute: minute,
    second: second,
    millisecond: millisecond,
    microsecond: microsecond,
    isUtc: isUtc,
  );

  /// The current time in ISO 8601 format.
  String toIso8601String() => now().toIso8601String();

  /// The current time as text, in the same format as [DateTime.toString].
  @override
  String toString() => now().toString();

  static void _checkRate(double rate) {
    if (rate.isFinite) return;
    throw ArgumentError.value(rate, 'rate', 'Must be finite');
  }

  /// The rate at which this clock moves right now.
  double get _currentRate => _isPaused ? 0.0 : _rate;

  int get _currentMicroseconds => _readingAt(_readRealTime());

  int _readRealTime() => _timeSource().microsecondsSinceEpoch;

  int _readingAt(int realMicroseconds) {
    final elapsed = realMicroseconds - _realMicroseconds;
    return _referenceMicroseconds + (elapsed * _currentRate).round();
  }

  /// Makes the current reading the new reference.
  ///
  /// Call this before a change of speed, so that the time does not jump.
  void _holdReading() {
    final realMicroseconds = _readRealTime();
    _referenceMicroseconds = _readingAt(realMicroseconds);
    _realMicroseconds = realMicroseconds;
  }
}
