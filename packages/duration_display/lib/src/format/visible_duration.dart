// packages/duration_display/lib/src/format/visible_duration.dart

import 'package:duration_display/src/model/duration_unit.dart';

/// One unit to show, with its number.
typedef DurationPart = ({DurationUnit unit, int value});

/// What is left to show of a duration once the display flags are applied.
final class VisibleDuration {
  /// Creates the visible [parts] of a duration, largest unit first.
  new({required List<DurationPart> parts, required bool isNegative})
    : parts = List.unmodifiable(parts),
      isNegative = isNegative && parts.any((part) => part.value > 0);

  /// The units to show, largest first. There is always at least one.
  final List<DurationPart> parts;

  /// Whether to show a minus sign.
  ///
  /// It is false when every visible number is zero, so `-0` never shows.
  final bool isNegative;

  /// The minus sign if [part] is the one that carries it, or an empty string.
  ///
  /// Only the first part carries the sign.
  String signOf(DurationPart part) =>
      isNegative && part == parts.first ? '-' : '';

  /// These parts without the zeros that follow the first number above zero.
  ///
  /// Leading zeros are kept, because the display flags already decided on
  /// them. With [maxUnits], only that many units are looked at, counted from
  /// the first number above zero.
  VisibleDuration withoutInnerZeros({int? maxUnits}) {
    final first = parts.indexWhere((part) => part.value > 0);
    if (first < 0) return this;

    final rest = parts.skip(first);
    return VisibleDuration(
      parts: [
        ...parts.take(first),
        ...(maxUnits == null ? rest : rest.take(maxUnits)).where(
          (part) => part.value > 0,
        ),
      ],
      isNegative: isNegative,
    );
  }
}
