// programs/widgetbook_workspace/lib/packages/duration_display/duration_headline.usecase.dart
import 'package:duration_display/duration_display.dart' show DurationHeadline;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

import '_shared.dart';

/// The largest unit big, and the rest small below it.
@widgetbook.UseCase(name: 'Interactive', type: DurationHeadline)
Widget buildDurationHeadlineInteractive(BuildContext context) {
  return DurationShowcase(
    variants: {'Headline': (context, value) => DurationHeadline(value: value)},
  );
}
