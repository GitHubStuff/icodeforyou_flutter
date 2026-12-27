// programs/widgetbook_workspace/lib/packages/ext_datetime/datetime_unit.usecase.dart
import 'package:ext_datetime/ext_datetime.dart' show DateTimeUnit;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// Interactive use case: pick a unit and see what `sublist()` returns.
///
/// Every unit is drawn in declaration order, coarsest first; the ones in
/// the chosen unit's `sublist()` are highlighted.
@widgetbook.UseCase(name: 'Interactive', type: DateTimeUnit)
Widget buildDateTimeUnitInteractive(BuildContext context) {
  final unit = context.knobs.object.dropdown<DateTimeUnit>(
    label: 'Unit',
    options: DateTimeUnit.values,
    initialOption: DateTimeUnit.minute,
    labelBuilder: (unit) => unit.name,
  );

  return _Stage(
    child: _Labelled(
      label: '${unit.name}.sublist()  ·  index ${unit.index}',
      child: _SublistDemo(unit: unit),
    ),
  );
}

/// Gallery use case: `sublist()` for every unit, coarsest first, so the
/// highlighted run shortens by one unit per row.
@widgetbook.UseCase(name: 'Sublist Gallery', type: DateTimeUnit)
Widget buildDateTimeUnitSublistGallery(BuildContext context) {
  return _Stage(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 32,
      children: [
        for (final unit in DateTimeUnit.values)
          _Labelled(
            label: '${unit.name}.sublist()',
            child: _SublistDemo(unit: unit),
          ),
      ],
    ),
  );
}

/// Draws every [DateTimeUnit] as a chip and highlights the members of
/// [unit]'s `sublist()`.
class _SublistDemo extends StatelessWidget {
  const _SublistDemo({required this.unit});

  final DateTimeUnit unit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final included = unit.sublist();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        for (final candidate in DateTimeUnit.values)
          Chip(
            label: Text(candidate.name),
            backgroundColor: included.contains(candidate)
                ? scheme.primaryContainer
                : null,
            labelStyle: TextStyle(
              color: included.contains(candidate)
                  ? scheme.onPrimaryContainer
                  : scheme.outline,
            ),
          ),
      ],
    );
  }
}

/// A gallery entry: [child] above a [label] naming what it shows.
class _Labelled extends StatelessWidget {
  const _Labelled({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        child,
        Text(label, style: Theme.of(context).textTheme.labelMedium),
      ],
    );
  }
}

/// Centred, padded, scrollable backdrop shared by every use case.
class _Stage extends StatelessWidget {
  const _Stage({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(48),
        child: child,
      ),
    );
  }
}
