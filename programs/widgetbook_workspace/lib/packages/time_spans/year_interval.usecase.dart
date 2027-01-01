// programs/widgetbook_workspace/lib/packages/time_spans/year_interval.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:time_spans/time_spans.dart' show YearInterval;
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/time_spans/class_stage.dart'
    show ClassStage, FactCard;

final DateTime _first = DateTime(1900);
final DateTime _last = DateTime(2100);

DateTime _dateKnob(
  BuildContext context, {
  required String label,
  required DateTime initialValue,
}) => context.knobs.dateTime(
  label: label,
  initialValue: initialValue,
  start: _first,
  end: _last,
);

/// The [YearInterval] between two dates, in either order.
@widgetbook.UseCase(name: 'Interactive', type: YearInterval)
Widget buildYearIntervalInteractive(BuildContext context) {
  final start = _dateKnob(
    context,
    label: 'Start',
    initialValue: DateTime(2000, 6, 15),
  );
  final finish = _dateKnob(
    context,
    label: 'Finish',
    initialValue: DateTime(2027),
  );
  final interval = YearInterval.of(start: start, finish: finish);

  return ClassStage(
    children: [
      FactCard(
        title: 'YearInterval.of',
        facts: {
          'years': interval.years,
          'milliseconds': interval.milliseconds,
          'order': interval.order.name,
        },
      ),
    ],
  );
}
