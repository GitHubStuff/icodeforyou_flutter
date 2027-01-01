// programs/widgetbook_workspace/lib/packages/time_spans/month.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:time_spans/time_spans.dart' show Month;
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/time_spans/class_stage.dart'
    show ClassStage, FactCard;

/// The length of every [Month], in a common or a leap year.
@widgetbook.UseCase(name: 'daysInMonth', type: Month)
Widget buildMonthDaysInMonth(BuildContext context) {
  final isLeapYear = context.knobs.boolean(
    label: 'Leap year',
    initialValue: true,
  );

  return ClassStage(
    children: [
      FactCard(
        title: 'daysInMonth(isLeapYear: $isLeapYear)',
        facts: {
          for (final month in Month.values)
            month.name: month.daysInMonth(isLeapYear: isLeapYear),
        },
      ),
    ],
  );
}
