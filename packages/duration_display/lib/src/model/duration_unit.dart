// packages/duration_display/lib/src/model/duration_unit.dart

/// The units that a duration is shown in, declared largest to smallest.
enum DurationUnit {
  /// Calendar years.
  year,

  /// Calendar months.
  month,

  /// Weeks of seven days.
  week,

  /// Days.
  day,

  /// Hours.
  hour,

  /// Minutes.
  minute,

  /// Seconds.
  second;

  /// Whether this unit is larger than [other].
  bool isLargerThan(DurationUnit other) => index < other.index;
}
