// programs/widgetbook_workspace/lib/packages/time_spans/extended_duration_unit.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:time_spans/time_spans.dart' show ExtendedDurationUnit;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/time_spans/class_stage.dart'
    show ClassStage, FactCard;

/// Every [ExtendedDurationUnit], from the largest to the smallest.
@widgetbook.UseCase(name: 'Values', type: ExtendedDurationUnit)
Widget buildExtendedDurationUnitValues(BuildContext context) => ClassStage(
  children: [
    FactCard(
      title: 'ExtendedDurationUnit.values',
      facts: {
        for (final unit in ExtendedDurationUnit.values)
          '${unit.index}': unit.name,
      },
    ),
  ],
);
