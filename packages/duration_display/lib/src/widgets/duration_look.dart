// packages/duration_display/lib/src/widgets/duration_look.dart

import 'package:duration_display/src/format/duration_format.dart';
import 'package:duration_display/src/format/duration_labels.dart';
import 'package:duration_display/src/format/visible_duration.dart';
import 'package:duration_display/src/model/calendar_duration.dart';
import 'package:flutter/widgets.dart';

/// What every look has in common: a duration, the display flags, the words,
/// and one spoken description for screen readers.
///
/// Extend it to add a look. Only [buildLook] is required.
abstract class DurationLook extends StatelessWidget {
  /// Creates a look for [value].
  const new({
    required this.value,
    this.format = const DurationFormat(),
    this.labels = const DurationLabels(),
    super.key,
  });

  /// The duration to show.
  final CalendarDuration value;

  /// The display flags.
  final DurationFormat format;

  /// The words for the units.
  final DurationLabels labels;

  /// Works out which units this look shows.
  @protected
  VisibleDuration resolve() => format.apply(value);

  /// Draws [visible], which is the result of [resolve].
  @protected
  Widget buildLook(BuildContext context, VisibleDuration visible);

  @override
  Widget build(BuildContext context) {
    final visible = resolve();
    return Semantics(
      label: labels.describe(visible),
      excludeSemantics: true,
      child: buildLook(context, visible),
    );
  }
}
