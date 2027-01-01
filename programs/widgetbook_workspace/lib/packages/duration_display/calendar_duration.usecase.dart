// programs/widgetbook_workspace/lib/packages/duration_display/calendar_duration.usecase.dart

import 'package:duration_display/duration_display.dart'
    show CalendarDuration, DurationUnit;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/duration_display/class_stage.dart'
    show ClassStage, FactCard;

final DateTime _first = DateTime(2000);
final DateTime _last = DateTime(2050);

/// The calendar time between two dates, and ways to count it differently.
@widgetbook.UseCase(name: 'between', type: CalendarDuration)
Widget buildCalendarDurationBetween(BuildContext context) {
  final start = context.knobs.dateTime(
    label: 'Start',
    initialValue: DateTime(2024),
    start: _first,
    end: _last,
  );
  final end = context.knobs.dateTime(
    label: 'End',
    initialValue: DateTime(2026, 4, 12, 6, 30, 15),
    start: _first,
    end: _last,
  );
  final duration = CalendarDuration.between(start, end);

  return ClassStage(
    children: [
      _DurationCard(title: 'CalendarDuration.between', duration: duration),
      _DurationCard(title: 'withoutWeeks()', duration: duration.withoutWeeks()),
    ],
  );
}

/// A [Duration] as calendar parts, which never include months or years.
@widgetbook.UseCase(name: 'fromDuration', type: CalendarDuration)
Widget buildCalendarDurationFromDuration(BuildContext context) {
  final hours = context.knobs.int.slider(
    label: 'Hours',
    initialValue: 1000,
    min: -5000,
    max: 5000,
  );

  return ClassStage(
    children: [
      _DurationCard(
        title: 'CalendarDuration.fromDuration',
        duration: CalendarDuration.fromDuration(Duration(hours: hours)),
      ),
    ],
  );
}

/// One duration with each [DurationUnit] counted in the next smaller one.
@widgetbook.UseCase(name: 'compressedAt', type: DurationUnit)
Widget buildDurationUnitCompressedAt(BuildContext context) {
  const duration = CalendarDuration(
    years: 1,
    months: 2,
    weeks: 1,
    days: 3,
    hours: 4,
    minutes: 5,
    seconds: 6,
  );

  return ClassStage(
    children: [
      FactCard(
        title: 'compressedAt',
        facts: {
          'original': duration,
          for (final unit in DurationUnit.values)
            if (unit.isLargerThan(DurationUnit.second))
              unit.name: duration.compressedAt(unit),
        },
      ),
    ],
  );
}

/// The members of a [duration].
class _DurationCard extends StatelessWidget {
  const new({required this.title, required this.duration});

  final String title;
  final CalendarDuration duration;

  @override
  Widget build(BuildContext context) => FactCard(
    title: title,
    facts: {
      for (final unit in DurationUnit.values)
        '${unit.name}s': duration.valueOf(unit),
      'isNegative': duration.isNegative,
      'isZero': duration.isZero,
      'totalDays': duration.totalDays,
    },
  );
}
