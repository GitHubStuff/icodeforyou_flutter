// packages/duration_display/lib/src/widgets/duration_sentence.dart

import 'package:duration_display/src/format/visible_duration.dart';
import 'package:duration_display/src/widgets/duration_look.dart';
import 'package:flutter/widgets.dart';

/// A duration in words, such as `2 years, 3 months and 4 days`.
///
/// It takes the text style of its surroundings and wraps like any text.
class DurationSentence extends DurationLook {
  /// Creates a sentence.
  const new({required super.value, super.format, super.labels, super.key});

  @override
  VisibleDuration resolve() => super.resolve().withoutInnerZeros();

  @override
  Widget buildLook(BuildContext context, VisibleDuration visible) => Text(
    labels.join([
      for (final part in visible.parts)
        '${visible.signOf(part)}${labels.quantity(part)}',
    ]),
  );
}
