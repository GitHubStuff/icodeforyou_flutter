// programs/widgetbook_workspace/lib/packages/contextual_reveal/contextual_reveal_presentation.usecase.dart

import 'package:contextual_reveal/contextual_reveal.dart'
    show ContextualReveal, ContextualRevealPresentation;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/contextual_reveal/class_stage.dart'
    show ClassStage, FactCard;

/// One card for each [ContextualRevealPresentation]; double-tap it to see
/// that presentation.
@widgetbook.UseCase(name: 'Values', type: ContextualRevealPresentation)
Widget buildContextualRevealPresentationValues(BuildContext context) =>
    ClassStage(
      children: [
        for (final presentation in ContextualRevealPresentation.values)
          ContextualReveal.shared(
            content: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Presented as ${presentation.name}'),
              ),
            ),
            doubleTapPresentation: presentation,
            child: FactCard(
              title: presentation.name,
              facts: const {'double-tap': 'shows the content this way'},
            ),
          ),
      ],
    );
