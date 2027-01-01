// programs/widgetbook_workspace/lib/packages/stacking_widgets/piled_widget.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:stacking_widgets/stacking_widgets.dart' show PiledWidget;
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/stacking_widgets/class_stage.dart'
    show ClassStage;

/// A [PiledWidget] moved away from its own place by knobs.
@widgetbook.UseCase(name: 'Interactive', type: PiledWidget)
Widget buildPiledWidgetInteractive(BuildContext context) {
  double offsetKnob(String label) => context.knobs.double.slider(
    label: label,
    initialValue: 30,
    min: -100,
    max: 100,
  );

  return ClassStage(
    children: [
      DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).colorScheme.outline),
        ),
        child: PiledWidget(
          offset: Offset(offsetKnob('dx'), offsetKnob('dy')),
          child: const FlutterLogo(size: 96),
        ),
      ),
      const Text('The frame is the place the child takes up'),
    ],
  );
}
