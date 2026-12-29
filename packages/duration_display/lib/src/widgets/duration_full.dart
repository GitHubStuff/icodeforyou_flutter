// packages/duration_display/lib/src/widgets/duration_full.dart

import 'package:duration_display/src/format/visible_duration.dart';
import 'package:duration_display/src/theme/duration_display_theme.dart';
import 'package:duration_display/src/widgets/captioned.dart';
import 'package:duration_display/src/widgets/duration_look.dart';
import 'package:flutter/widgets.dart';

/// A duration at full size, with each number centered above its caption.
class DurationFull extends DurationLook {
  /// Creates a full-size look that runs along [axis].
  const new({
    required super.value,
    this.axis = Axis.horizontal,
    super.format,
    super.labels,
    super.key,
  });

  /// Whether the units run across or down.
  ///
  /// Across, they wrap to another line when there is not enough room.
  final Axis axis;

  static const double _minUnitWidth = 72;

  @override
  Widget buildLook(BuildContext context, VisibleDuration visible) {
    final theme = DurationDisplayTheme.of(context);
    final units = [
      for (final part in visible.parts)
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: _minUnitWidth),
          child: Captioned(
            caption: labels.name(part.unit, part.value),
            captionStyle: theme.captionStyle,
            child: Text(
              '${visible.signOf(part)}${part.value}',
              style: theme.numberStyle,
            ),
          ),
        ),
    ];

    return switch (axis) {
      Axis.horizontal => Wrap(
        spacing: theme.spacing,
        runSpacing: theme.spacing,
        children: units,
      ),
      Axis.vertical => Column(
        mainAxisSize: MainAxisSize.min,
        spacing: theme.spacing,
        children: units,
      ),
    };
  }
}
