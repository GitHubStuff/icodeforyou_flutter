// programs/widgetbook_workspace/lib/packages/time_spans/year.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:time_spans/time_spans.dart' show Year;
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/time_spans/class_stage.dart'
    show ClassStage, FactCard;

/// A [Year] chosen with a knob.
@widgetbook.UseCase(name: 'Interactive', type: Year)
Widget buildYearInteractive(BuildContext context) {
  final year = context.knobs.int.slider(
    label: 'Year',
    initialValue: 2028,
    min: 1890,
    max: 2110,
  );

  return ClassStage(children: [_YearCard(Year(year))]);
}

/// The century rule: only every fourth century starts with a leap year.
@widgetbook.UseCase(name: 'Leap Year Gallery', type: Year)
Widget buildYearLeapYearGallery(BuildContext context) => const ClassStage(
  children: [
    _YearCard(Year(1900)),
    _YearCard(Year(2000)),
    _YearCard(Year(2027)),
    _YearCard(Year(2028)),
  ],
);

/// The members of one [year].
class _YearCard extends StatelessWidget {
  const new(this.year);

  final Year year;

  @override
  Widget build(BuildContext context) => FactCard(
    title: '${year.year}',
    facts: {'isLeapYear': year.isLeapYear, 'inDays': year.inDays},
  );
}
