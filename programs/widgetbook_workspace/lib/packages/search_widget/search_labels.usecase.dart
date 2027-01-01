// programs/widgetbook_workspace/lib/packages/search_widget/search_labels.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:search_widget/search_widget.dart'
    show SearchLabels, SearchWidget;
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/search_widget/class_stage.dart'
    show ClassStage, FactCard;
import 'package:widgetbook_workspace/packages/speech_input/simulated_speech_input.dart'
    show SimulatedSpeechInput;

/// A [SearchWidget] whose [SearchLabels] are set with knobs.
///
/// Only the hint is visible; screen readers and tooltips use the others.
@widgetbook.UseCase(name: 'Interactive', type: SearchLabels)
Widget buildSearchLabelsInteractive(BuildContext context) {
  const defaults = SearchLabels();
  final labels = SearchLabels(
    hint: context.knobs.string(label: 'hint', initialValue: 'Find a setting'),
    searchIcon: context.knobs.string(
      label: 'searchIcon',
      initialValue: defaults.searchIcon,
    ),
    startDictation: context.knobs.string(
      label: 'startDictation',
      initialValue: defaults.startDictation,
    ),
    stopDictation: context.knobs.string(
      label: 'stopDictation',
      initialValue: defaults.stopDictation,
    ),
  );

  return ClassStage(
    children: [
      SearchWidget(
        speechInput: SimulatedSpeechInput(words: 'Hello world'),
        labels: labels,
      ),
      FactCard(
        title: 'SearchLabels',
        facts: {
          'hint': labels.hint,
          'searchIcon': labels.searchIcon,
          'startDictation': labels.startDictation,
          'stopDictation': labels.stopDictation,
        },
      ),
    ],
  );
}
