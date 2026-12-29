// packages/duration_display/lib/src/format/duration_format.dart

import 'package:duration_display/src/format/visible_duration.dart';
import 'package:duration_display/src/model/calendar_duration.dart';
import 'package:duration_display/src/model/duration_unit.dart';
import 'package:flutter/foundation.dart' show immutable;

/// The display flags that every look shares.
@immutable
final class DurationFormat {
  /// Creates a set of display flags.
  const new({
    this.showLeadingZeros = false,
    this.showWeeks = true,
    this.compressAt,
    this.smallestUnit = DurationUnit.second,
  });

  /// Whether to show the zeros to the left of the first number above zero.
  final bool showLeadingZeros;

  /// Whether to show weeks. When false, they are counted as days.
  final bool showWeeks;

  /// The unit to count, with every larger one, in the next smaller unit.
  ///
  /// With [DurationUnit.month], years and months become weeks.
  final DurationUnit? compressAt;

  /// The smallest unit to show. Anything smaller is left out, not rounded up.
  final DurationUnit smallestUnit;

  /// The largest unit that these flags can show.
  DurationUnit get largestUnit => DurationUnit.values.firstWhere(_includes);

  /// Works out which units of [duration] to show.
  ///
  /// Zeros between and after other numbers are kept. A duration of zero shows
  /// the smallest unit. The units from [alwaysShowFrom] down are shown even
  /// when they are leading zeros.
  ///
  /// Throws an [ArgumentError] if the flags hide the unit that they count in:
  /// when [compressAt] is not larger than [smallestUnit], or when
  /// [smallestUnit] is the week and [showWeeks] is false.
  VisibleDuration apply(
    CalendarDuration duration, {
    DurationUnit? alwaysShowFrom,
  }) {
    _checkFlags();

    final value = _convert(duration);
    final parts = [
      for (final unit in DurationUnit.values)
        if (_includes(unit)) (unit: unit, value: value.valueOf(unit)),
    ];

    return VisibleDuration(
      parts: showLeadingZeros
          ? parts
          : _withoutLeadingZeros(parts, alwaysShowFrom),
      isNegative: value.isNegative,
    );
  }

  CalendarDuration _convert(CalendarDuration duration) {
    final unit = compressAt;
    final value = unit == null ? duration : duration.compressedAt(unit);
    return showWeeks ? value : value.withoutWeeks();
  }

  bool _includes(DurationUnit unit) {
    final largest = compressAt;
    if (largest != null && !largest.isLargerThan(unit)) return false;
    if (unit == DurationUnit.week && !showWeeks) return false;
    return !smallestUnit.isLargerThan(unit);
  }

  static List<DurationPart> _withoutLeadingZeros(
    List<DurationPart> parts,
    DurationUnit? alwaysShowFrom,
  ) {
    final first = parts.indexWhere(
      (part) =>
          part.value > 0 ||
          (alwaysShowFrom != null && !part.unit.isLargerThan(alwaysShowFrom)),
    );
    return first < 0 ? [parts.last] : parts.sublist(first);
  }

  void _checkFlags() {
    final unit = compressAt;
    if (unit != null && !unit.isLargerThan(smallestUnit)) {
      throw ArgumentError.value(
        unit,
        'compressAt',
        'Must be larger than smallestUnit ($smallestUnit)',
      );
    }
    if (smallestUnit == DurationUnit.week && !showWeeks) {
      throw ArgumentError.value(
        smallestUnit,
        'smallestUnit',
        'Must not be the week when showWeeks is false',
      );
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DurationFormat &&
          showLeadingZeros == other.showLeadingZeros &&
          showWeeks == other.showWeeks &&
          compressAt == other.compressAt &&
          smallestUnit == other.smallestUnit;

  @override
  int get hashCode =>
      Object.hash(showLeadingZeros, showWeeks, compressAt, smallestUnit);
}
