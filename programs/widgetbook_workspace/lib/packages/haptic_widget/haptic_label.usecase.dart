// programs/widgetbook_workspace/lib/packages/haptic_widget/haptic_label.usecase.dart

import 'package:haptic_widget/haptic_widget.dart' show HapticLabel;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/haptic_widget/class_stage.dart'
    show ClassStage;

/// Every kind of [HapticLabel], with the text set by a knob.
@widgetbook.UseCase(name: 'Gallery', type: HapticLabel)
Widget buildHapticLabelGallery(BuildContext context) {
  final text = context.knobs.string(label: 'Text', initialValue: 'Label');

  return ClassStage(
    children: [
      HapticLabel.light('$text (light)'),
      HapticLabel.medium('$text (medium)'),
      HapticLabel.heavy('$text (heavy)'),
      HapticLabel.selection('$text (selection)'),
      HapticLabel.vibrate('$text (vibrate)'),
      HapticLabel.success('$text (success)'),
      HapticLabel.warning('$text (warning)'),
      HapticLabel.error('$text (error)'),
      HapticLabel.none('$text (none)'),
    ],
  );
}
