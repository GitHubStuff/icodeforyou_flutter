// programs/widgetbook_workspace/lib/packages/place_holder_widget/place_holder_screen.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:place_holder_widget/place_holder_widget.dart'
    show PlaceholderScreen;
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const Widget _customBody = Icon(Icons.bar_chart, size: 128);

/// [PlaceholderScreen.withString] with knobs for the string and the body.
@widgetbook.UseCase(name: 'Interactive', type: PlaceholderScreen)
Widget buildPlaceholderScreenInteractive(BuildContext context) {
  final title = context.knobs.string(
    label: 'String',
    initialValue: 'Reports',
  );
  final hasBody = context.knobs.boolean(label: 'Custom body');

  return PlaceholderScreen.withString(
    title,
    body: hasBody ? _customBody : null,
  );
}

/// No parameters: the bundled image alone.
@widgetbook.UseCase(name: 'Default', type: PlaceholderScreen)
Widget buildPlaceholderScreenDefault(BuildContext context) {
  return const PlaceholderScreen();
}

/// A header and a body of the caller's own.
@widgetbook.UseCase(name: 'Header and body', type: PlaceholderScreen)
Widget buildPlaceholderScreenHeaderAndBody(BuildContext context) {
  return const PlaceholderScreen(
    header: Text('Any widget can be the header'),
    body: _customBody,
  );
}

/// A string header, which is styled and wraps in the center.
@widgetbook.UseCase(name: 'withString', type: PlaceholderScreen)
Widget buildPlaceholderScreenWithString(BuildContext context) {
  return PlaceholderScreen.withString(
    'A long title wraps onto more than one line and stays centered on a phone',
  );
}
