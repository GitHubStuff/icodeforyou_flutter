// programs/widgetbook_workspace/lib/packages/duration_display/duration_sentence.usecase.dart
import 'package:duration_display/duration_display.dart' show DurationSentence;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

import '_shared.dart';

/// The whole duration as a sentence.
@widgetbook.UseCase(name: 'Interactive', type: DurationSentence)
Widget buildDurationSentenceInteractive(BuildContext context) {
  return DurationShowcase(
    variants: {'Sentence': (context, value) => DurationSentence(value: value)},
  );
}
