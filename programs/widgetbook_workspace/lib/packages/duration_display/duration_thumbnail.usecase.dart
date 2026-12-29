// programs/widgetbook_workspace/lib/packages/duration_display/duration_thumbnail.usecase.dart
import 'package:duration_display/duration_display.dart' show DurationThumbnail;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

import '_shared.dart';

/// Two units, then all of them, each in a pill.
@widgetbook.UseCase(name: 'Interactive', type: DurationThumbnail)
Widget buildDurationThumbnailInteractive(BuildContext context) {
  return DurationShowcase(
    variants: {
      'Two units': (context, value) =>
          Chip(label: DurationThumbnail(value: value)),
      'All units': (context, value) =>
          Chip(label: DurationThumbnail(value: value, maxUnits: 7)),
    },
  );
}
