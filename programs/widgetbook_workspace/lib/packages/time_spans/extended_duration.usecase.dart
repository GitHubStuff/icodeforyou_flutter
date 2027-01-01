// programs/widgetbook_workspace/lib/packages/time_spans/extended_duration.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:time_spans/time_spans.dart' show ExtendedDuration;
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/time_spans/class_stage.dart'
    show ClassStage, FactCard;

/// A period built from calendar and clock parts, which are carried over
/// into the next larger unit.
@widgetbook.UseCase(name: 'period', type: ExtendedDuration)
Widget buildExtendedDurationPeriod(BuildContext context) {
  int part(String label, int initialValue) => context.knobs.int.slider(
    label: label,
    initialValue: initialValue,
    max: 100,
  );

  return ClassStage(
    children: [
      _DurationCard(
        title: 'ExtendedDuration.period',
        duration: ExtendedDuration.period(
          years: part('Years', 1),
          months: part('Months', 14),
          weeks: part('Weeks', 1),
          days: part('Days', 10),
          hours: part('Hours', 30),
          minutes: part('Minutes', 90),
          seconds: part('Seconds', 75),
        ),
      ),
    ],
  );
}

/// A [Duration] split into weeks and smaller units.
///
/// It never has months or years, because their length is unknown.
@widgetbook.UseCase(name: 'from', type: ExtendedDuration)
Widget buildExtendedDurationFrom(BuildContext context) {
  final hours = context.knobs.int.slider(
    label: 'Hours',
    initialValue: 1000,
    min: -5000,
    max: 5000,
  );

  return ClassStage(
    children: [
      _DurationCard(
        title: 'ExtendedDuration.from',
        duration: ExtendedDuration.from(Duration(hours: hours)),
      ),
    ],
  );
}

/// The parts of a [duration] and the [Duration] they add up to.
class _DurationCard extends StatelessWidget {
  const new({required this.title, required this.duration});

  final String title;
  final ExtendedDuration duration;

  @override
  Widget build(BuildContext context) => FactCard(
    title: title,
    facts: {
      'years': duration.years,
      'months': duration.months,
      'weeks': duration.weeks,
      'days': duration.days,
      'hours': duration.hours,
      'minutes': duration.minutes,
      'seconds': duration.seconds,
      'milliseconds': duration.milliseconds,
      'microseconds': duration.microseconds,
      'toDuration()': duration.toDuration(),
    },
  );
}
