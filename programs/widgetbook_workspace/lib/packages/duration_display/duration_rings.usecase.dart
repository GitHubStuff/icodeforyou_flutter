// programs/widgetbook_workspace/lib/packages/duration_display/duration_rings.usecase.dart
import 'package:duration_display/duration_display.dart' show DurationRings;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

import '_shared.dart';

/// Rings that fill toward the next larger unit.
@widgetbook.UseCase(name: 'Interactive', type: DurationRings)
Widget buildDurationRingsInteractive(BuildContext context) {
  return DurationShowcase(
    variants: {'Rings': (context, value) => DurationRings(value: value)},
  );
}
