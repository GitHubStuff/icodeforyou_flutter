// programs/widgetbook_workspace/lib/packages/time_spans/span.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:time_spans/time_spans.dart' show Span;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/time_spans/class_stage.dart'
    show ClassStage, FactCard;

/// The calendar and clock constants that [Span] holds.
@widgetbook.UseCase(name: 'Constants', type: Span)
Widget buildSpanConstants(BuildContext context) => const ClassStage(
  children: [
    FactCard(
      title: 'Calendar',
      facts: {
        'kFebruary': Span.kFebruary,
        'kMarch': Span.kMarch,
        'kLeapDay': Span.kLeapDay,
        'kFeb28': Span.kFeb28,
        'kMar1': Span.kMar1,
        'kMonthsPerYear': Span.kMonthsPerYear,
        'kDaysPerWeek': Span.kDaysPerWeek,
      },
    ),
    FactCard(
      title: 'Average days per month',
      facts: {
        'kCommonYearAvg': Span.kCommonYearAvg,
        'kJulianCycleAvg': Span.kJulianCycleAvg,
        'kCenturyAvg': Span.kCenturyAvg,
        'kGregorianCycleAvg': Span.kGregorianCycleAvg,
      },
    ),
    FactCard(
      title: 'Clock',
      facts: {
        'kHoursPerDay': Span.kHoursPerDay,
        'kMinutesPerHour': Span.kMinutesPerHour,
        'kSecondsPerMinute': Span.kSecondsPerMinute,
        'kMillisecondsPerSecond': Span.kMillisecondsPerSecond,
        'kMicrosecondsPerMillisecond': Span.kMicrosecondsPerMillisecond,
      },
    ),
    FactCard(
      title: 'Offsets for date arithmetic',
      facts: {
        'kZeroYears': Span.kZeroYears,
        'kOneYear': Span.kOneYear,
        'kMonthAfterFebruary': Span.kMonthAfterFebruary,
        'kNextMonthOffset': Span.kNextMonthOffset,
        'kDayBeforeFirst': Span.kDayBeforeFirst,
      },
    ),
  ],
);
