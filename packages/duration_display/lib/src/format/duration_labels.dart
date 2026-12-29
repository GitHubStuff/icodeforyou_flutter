// packages/duration_display/lib/src/format/duration_labels.dart

import 'package:duration_display/src/format/visible_duration.dart';
import 'package:duration_display/src/model/duration_unit.dart';

/// The words for the units, in English.
///
/// For another language, extend this class and override its methods.
class DurationLabels {
  /// Creates the English labels.
  const new();

  /// The shortest label for [unit], such as `mo`.
  String symbol(DurationUnit unit) => switch (unit) {
    DurationUnit.year => 'y',
    DurationUnit.month => 'mo',
    DurationUnit.week => 'w',
    DurationUnit.day => 'd',
    DurationUnit.hour => 'h',
    DurationUnit.minute => 'm',
    DurationUnit.second => 's',
  };

  /// A short caption for [unit], such as `min`.
  String abbreviation(DurationUnit unit) => switch (unit) {
    DurationUnit.year => 'yr',
    DurationUnit.month => 'mo',
    DurationUnit.week => 'wk',
    DurationUnit.day => 'day',
    DurationUnit.hour => 'hr',
    DurationUnit.minute => 'min',
    DurationUnit.second => 'sec',
  };

  /// The full name of [unit] for [count] of them, such as `month` or `months`.
  String name(DurationUnit unit, int count) =>
      count == 1 ? unit.name : '${unit.name}s';

  /// The number and full name of [part], such as `3 months`.
  String quantity(DurationPart part) =>
      '${part.value} ${name(part.unit, part.value)}';

  /// Joins [items] into a list, such as `2 years, 3 months and 1 week`.
  String join(List<String> items) => items.length < 2
      ? items.join()
      : '${items.take(items.length - 1).join(', ')} and ${items.last}';

  /// Marks [text] as negative, in words.
  String negate(String text) => 'minus $text';

  /// What a screen reader says for [visible], such as `2 years and 3 months`.
  ///
  /// Zeros are left out, unless everything is zero.
  String describe(VisibleDuration visible) {
    final parts = visible.parts.where((part) => part.value > 0);
    if (parts.isEmpty) return quantity(visible.parts.last);

    final text = join(parts.map(quantity).toList());
    return visible.isNegative ? negate(text) : text;
  }
}
