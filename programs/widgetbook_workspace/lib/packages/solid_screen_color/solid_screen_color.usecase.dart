// programs/widgetbook_workspace/lib/packages/solid_screen_color/solid_screen_color.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:solid_screen_color/solid_screen_color.dart'
    show SolidScreenColor;
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// [SolidScreenColor] with a knob for its color.
///
/// On a phone the status bar and the navigation bar take the color too.
@widgetbook.UseCase(name: 'Interactive', type: SolidScreenColor)
Widget buildSolidScreenColorInteractive(BuildContext context) {
  final color = context.knobs.color(
    label: 'Color',
    initialValue: Colors.indigo,
  );

  return SolidScreenColor(color: color);
}

/// [SolidScreenColor] as it is without a color: black.
@widgetbook.UseCase(name: 'Default', type: SolidScreenColor)
Widget buildSolidScreenColorDefault(BuildContext context) =>
    const SolidScreenColor();
