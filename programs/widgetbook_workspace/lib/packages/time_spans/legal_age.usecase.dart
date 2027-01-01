// programs/widgetbook_workspace/lib/packages/time_spans/legal_age.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:time_spans/time_spans.dart' show LeapDayPolicy, LegalAge;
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

/// The [LegalAge] of a person on a given date.
@widgetbook.UseCase(name: 'Interactive', type: LegalAge)
Widget buildLegalAgeInteractive(BuildContext context) {
  final birth = _dateKnob(
    context,
    label: 'Birth',
    initialValue: DateTime(2008, 2, 29),
  );
  final asOf = _dateKnob(
    context,
    label: 'As of',
    initialValue: DateTime(2026, 2, 28),
  );
  final policy = context.knobs.object.dropdown<LeapDayPolicy>(
    label: 'Leap day policy',
    options: LeapDayPolicy.values,
    initialOption: LeapDayPolicy.feb28,
    labelBuilder: (policy) => policy.name,
  );
  final minimumYears = context.knobs.int.slider(
    label: 'Minimum years',
    initialValue: 18,
    max: 100,
  );
  final age = LegalAge.of(birth: birth, asOf: asOf, leapDayPolicy: policy);

  return ClassStage(
    children: [
      FactCard(
        title: 'LegalAge.of',
        facts: {
          'years': age.years,
          'isAtLeast($minimumYears)': age.isAtLeast(minimumYears),
        },
      ),
    ],
  );
}

/// Someone born on a leap day, around their birthday in a common year.
///
/// Only on February 28 do the two policies disagree.
@widgetbook.UseCase(name: 'Comparison', type: LeapDayPolicy)
Widget buildLeapDayPolicyComparison(BuildContext context) {
  final birth = DateTime(2008, 2, 29);
  final dates = {
    'February 27, 2026': DateTime(2026, 2, 27),
    'February 28, 2026': DateTime(2026, 2, 28),
    'March 1, 2026': DateTime(2026, 3),
  };

  return ClassStage(
    children: [
      const Text('Years completed since February 29, 2008'),
      for (final policy in LeapDayPolicy.values)
        FactCard(
          title: policy.name,
          facts: {
            for (final MapEntry(key: label, value: date) in dates.entries)
              label: LegalAge.of(
                birth: birth,
                asOf: date,
                leapDayPolicy: policy,
              ).years,
          },
        ),
    ],
  );
}
