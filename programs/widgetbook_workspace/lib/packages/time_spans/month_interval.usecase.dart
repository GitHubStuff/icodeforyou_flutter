// programs/widgetbook_workspace/lib/packages/time_spans/month_interval.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:time_spans/time_spans.dart' show MonthInterval, MonthPolicy;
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

/// Everything [MonthInterval] computes from two dates.
@widgetbook.UseCase(name: 'Interactive', type: MonthInterval)
Widget buildMonthIntervalInteractive(BuildContext context) {
  final start = _dateKnob(
    context,
    label: 'Start',
    initialValue: DateTime(2027, 1, 31),
  );
  final finish = _dateKnob(
    context,
    label: 'Finish',
    initialValue: DateTime(2028, 2, 29),
  );
  final policy = context.knobs.object.dropdown<MonthPolicy>(
    label: 'Month policy',
    options: MonthPolicy.values,
    initialOption: MonthPolicy.clamp,
    labelBuilder: (policy) => policy.name,
  );
  final months = MonthInterval.completedMonths(start, finish);

  return ClassStage(
    children: [
      FactCard(
        title: 'MonthInterval',
        facts: {
          'completedMonths': months,
          'completedYears': MonthInterval.completedYears(start, finish),
          'monthCounter': MonthInterval.monthCounter(
            start: start,
            finish: finish,
            monthPolicy: policy,
          ),
          'microsecondMonths': MonthInterval.microsecondMonths(
            start,
            finish,
            policy,
          ),
          'averageDaysPerMonth($months)': MonthInterval.averageDaysPerMonth(
            months,
          ),
        },
      ),
    ],
  );
}

/// One month after January 31, which has no counterpart in February.
@widgetbook.UseCase(name: 'Comparison', type: MonthPolicy)
Widget buildMonthPolicyComparison(BuildContext context) {
  final start = DateTime(2027, 1, 31);
  final finish = DateTime(2027, 3);

  return ClassStage(
    children: [
      const Text('January 31 to March 1, 2027'),
      for (final policy in MonthPolicy.values)
        FactCard(
          title: policy.name,
          facts: {
            'monthCounter': MonthInterval.monthCounter(
              start: start,
              finish: finish,
              monthPolicy: policy,
            ),
            'microsecondMonths': MonthInterval.microsecondMonths(
              start,
              finish,
              policy,
            ),
          },
        ),
    ],
  );
}
