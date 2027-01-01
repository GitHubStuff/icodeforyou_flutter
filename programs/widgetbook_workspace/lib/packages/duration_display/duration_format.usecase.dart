// programs/widgetbook_workspace/lib/packages/duration_display/duration_format.usecase.dart

import 'package:duration_display/duration_display.dart'
    show
        CalendarDuration,
        DurationFormat,
        DurationFull,
        DurationLabels,
        DurationPart,
        DurationUnit,
        VisibleDuration;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/duration_display/class_stage.dart'
    show ClassStage, FactCard;

/// Has a zero between two other values, for the formats to deal with.
const CalendarDuration _sample = CalendarDuration(
  months: 2,
  weeks: 1,
  days: 3,
  minutes: 5,
  seconds: 9,
);

/// A [DurationFormat] set with knobs, and the look it gives.
@widgetbook.UseCase(name: 'Interactive', type: DurationFormat)
Widget buildDurationFormatInteractive(BuildContext context) {
  final format = DurationFormat(
    showLeadingZeros: context.knobs.boolean(label: 'showLeadingZeros'),
    showWeeks: context.knobs.boolean(label: 'showWeeks', initialValue: true),
    compressAt: context.knobs.objectOrNull.dropdown<DurationUnit>(
      label: 'compressAt',
      options: const [DurationUnit.year, DurationUnit.month, DurationUnit.week],
      labelBuilder: (unit) => unit.name,
    ),
    smallestUnit: context.knobs.object.dropdown<DurationUnit>(
      label: 'smallestUnit',
      options: const [
        DurationUnit.day,
        DurationUnit.hour,
        DurationUnit.minute,
        DurationUnit.second,
      ],
      initialOption: DurationUnit.second,
      labelBuilder: (unit) => unit.name,
    ),
  );

  return ClassStage(
    children: [
      DurationFull(value: _sample, format: format),
      FactCard(
        title: 'DurationFormat',
        facts: {
          'largestUnit': format.largestUnit.name,
          'apply': _describe(format.apply(_sample)),
        },
      ),
    ],
  );
}

/// The same duration with and without the zeros inside it.
@widgetbook.UseCase(name: 'withoutInnerZeros', type: VisibleDuration)
Widget buildVisibleDurationWithoutInnerZeros(BuildContext context) {
  final maxUnits = context.knobs.int.slider(
    label: 'maxUnits',
    initialValue: 3,
    min: 1,
    max: DurationUnit.values.length,
  );
  final visible = const DurationFormat().apply(_sample);

  return ClassStage(
    children: [
      FactCard(
        title: 'VisibleDuration',
        facts: {
          'parts': _describe(visible),
          'isNegative': visible.isNegative,
          'withoutInnerZeros()': _describe(visible.withoutInnerZeros()),
          'withoutInnerZeros(maxUnits: $maxUnits)': _describe(
            visible.withoutInnerZeros(maxUnits: maxUnits),
          ),
        },
      ),
    ],
  );
}

/// The default [DurationLabels] beside a German translation of them.
@widgetbook.UseCase(name: 'Translation', type: DurationLabels)
Widget buildDurationLabelsTranslation(BuildContext context) => const ClassStage(
  children: [
    _LabelsDemo(title: 'DurationLabels', labels: DurationLabels()),
    _LabelsDemo(title: 'A subclass in German', labels: _GermanLabels()),
  ],
);

String _describe(VisibleDuration visible) => [
  for (final DurationPart part in visible.parts)
    '${visible.signOf(part)}${part.value} ${part.unit.name}',
].join(', ');

/// A look that uses [labels], above the texts they supply.
class _LabelsDemo extends StatelessWidget {
  const new({required this.title, required this.labels});

  final String title;
  final DurationLabels labels;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 16,
    children: [
      DurationFull(value: _sample, labels: labels),
      FactCard(
        title: title,
        facts: {
          'describe': labels.describe(const DurationFormat().apply(_sample)),
          for (final unit in DurationUnit.values)
            unit.name:
                '${labels.symbol(unit)}, ${labels.abbreviation(unit)}, '
                '${labels.name(unit, 2)}',
        },
      ),
    ],
  );
}

final class _GermanLabels extends DurationLabels {
  const new();

  @override
  String name(DurationUnit unit, int count) {
    final (one, many) = switch (unit) {
      DurationUnit.year => ('Jahr', 'Jahre'),
      DurationUnit.month => ('Monat', 'Monate'),
      DurationUnit.week => ('Woche', 'Wochen'),
      DurationUnit.day => ('Tag', 'Tage'),
      DurationUnit.hour => ('Stunde', 'Stunden'),
      DurationUnit.minute => ('Minute', 'Minuten'),
      DurationUnit.second => ('Sekunde', 'Sekunden'),
    };
    return count == 1 ? one : many;
  }

  @override
  String join(List<String> items) => items.length < 2
      ? items.join()
      : '${items.take(items.length - 1).join(', ')} und ${items.last}';

  @override
  String negate(String text) => 'minus $text';
}
