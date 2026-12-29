// packages/duration_display/lib/src/widgets/duration_thumbnail.dart

import 'package:duration_display/src/format/visible_duration.dart';
import 'package:duration_display/src/theme/duration_display_theme.dart';
import 'package:duration_display/src/widgets/duration_look.dart';
import 'package:flutter/widgets.dart';

/// A duration on one short line, such as `2y 3mo`, for pills and small texts.
///
/// It takes the text style of its surroundings. When there is not enough room
/// it ends in an ellipsis.
class DurationThumbnail extends DurationLook {
  /// Creates a thumbnail that shows at most [maxUnits] units.
  const new({
    required super.value,
    this.maxUnits = 2,
    super.format,
    super.labels,
    super.key,
  }) : assert(maxUnits > 0, 'maxUnits must be at least 1');

  /// How many units to look at, counted from the first number above zero.
  ///
  /// Zeros among them are left out, so fewer can show.
  final int maxUnits;

  @override
  VisibleDuration resolve() =>
      super.resolve().withoutInnerZeros(maxUnits: maxUnits);

  @override
  Widget buildLook(BuildContext context, VisibleDuration visible) {
    final parts = [
      for (final part in visible.parts)
        '${visible.signOf(part)}${part.value}${labels.symbol(part.unit)}',
    ];
    return Text(
      parts.join(' '),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontFeatures: DurationDisplayTheme.tabularFigures),
    );
  }
}
