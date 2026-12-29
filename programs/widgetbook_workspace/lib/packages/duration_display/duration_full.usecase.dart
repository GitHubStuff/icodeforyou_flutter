// programs/widgetbook_workspace/lib/packages/duration_display/duration_full.usecase.dart
import 'package:duration_display/duration_display.dart' show DurationFull;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

import '_shared.dart';

/// Every number above its caption, across and down.
@widgetbook.UseCase(name: 'Interactive', type: DurationFull)
Widget buildDurationFullInteractive(BuildContext context) {
  return DurationShowcase(
    variants: {
      'Horizontal': (context, value) => DurationFull(value: value),
      'Vertical': (context, value) =>
          DurationFull(value: value, axis: Axis.vertical),
    },
  );
}
