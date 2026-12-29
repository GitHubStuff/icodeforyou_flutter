// packages/duration_display/lib/src/format/ring_fill.dart

import 'package:duration_display/src/format/duration_format.dart';
import 'package:duration_display/src/format/visible_duration.dart';
import 'package:duration_display/src/model/calendar_cycle.dart';
import 'package:duration_display/src/model/duration_unit.dart';

const double _daysPerMonth = daysPerCycle / monthsPerCycle;

/// How full the ring around [part] is, from 0 to 1.
///
/// A ring fills toward the next larger unit that [format] shows. The largest
/// unit has nothing to fill toward, so its ring is full unless it is zero.
double ringFill(DurationPart part, DurationFormat format) {
  if (part.value == 0) return 0;
  if (part.unit == format.largestUnit) return 1;

  final size = switch (part.unit) {
    DurationUnit.year => part.value,
    DurationUnit.month => DateTime.monthsPerYear,
    DurationUnit.week => _daysPerMonth / DateTime.daysPerWeek,
    DurationUnit.day => format.showWeeks ? DateTime.daysPerWeek : _daysPerMonth,
    DurationUnit.hour => Duration.hoursPerDay,
    DurationUnit.minute => Duration.minutesPerHour,
    DurationUnit.second => Duration.secondsPerMinute,
  };
  return (part.value / size).clamp(0, 1).toDouble();
}
