// packages/duration_display/lib/src/widgets/duration_headline.dart

import 'package:duration_display/src/format/visible_duration.dart';
import 'package:duration_display/src/theme/duration_display_theme.dart';
import 'package:duration_display/src/widgets/duration_look.dart';
import 'package:flutter/widgets.dart';

/// A duration with its largest unit big and the rest in small text below.
class DurationHeadline extends DurationLook {
  /// Creates a headline.
  const new({required super.value, super.format, super.labels, super.key});

  @override
  VisibleDuration resolve() => super.resolve().withoutInnerZeros();

  @override
  Widget buildLook(BuildContext context, VisibleDuration visible) {
    final theme = DurationDisplayTheme.of(context);
    final first = visible.parts.first;
    final rest = visible.parts.skip(1).map(labels.quantity);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: '${visible.signOf(first)}${first.value}',
            style: theme.headlineStyle,
            children: [
              TextSpan(
                text: ' ${labels.name(first.unit, first.value)}',
                style: theme.headlineUnitStyle,
              ),
            ],
          ),
        ),
        if (rest.isNotEmpty) Text(rest.join(', '), style: theme.captionStyle),
      ],
    );
  }
}
