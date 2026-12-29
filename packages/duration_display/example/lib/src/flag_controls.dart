// packages/duration_display/example/lib/src/flag_controls.dart

import 'package:duration_display/duration_display.dart';
import 'package:material_ui/material_ui.dart';

/// Controls for each flag of a [DurationFormat].
///
/// They offer only the combinations that a [DurationFormat] accepts.
class FlagControls extends StatelessWidget {
  /// Creates controls that show [format].
  const new({required this.format, required this.onChanged, super.key});

  /// The current flags.
  final DurationFormat format;

  /// Called with the new flags when one of them changes.
  final ValueChanged<DurationFormat> onChanged;

  static const DurationUnit _week = DurationUnit.week;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 16,
    runSpacing: 12,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      FilterChip(
        label: const Text('showLeadingZeros'),
        selected: format.showLeadingZeros,
        onSelected: (value) => _change(showLeadingZeros: value),
      ),
      FilterChip(
        label: const Text('showWeeks'),
        selected: format.showWeeks,
        onSelected: format.smallestUnit == _week
            ? null
            : (value) => _change(showWeeks: value),
      ),
      _UnitMenu(
        label: 'compressAt',
        selected: format.compressAt,
        units: [
          null,
          for (final unit in DurationUnit.values)
            if (unit.isLargerThan(format.smallestUnit)) unit,
        ],
        onSelected: (unit) => _change(compressAt: () => unit),
      ),
      _UnitMenu(
        label: 'smallestUnit',
        selected: format.smallestUnit,
        units: [
          for (final unit in DurationUnit.values)
            if (_canBeSmallest(unit)) unit,
        ],
        onSelected: (unit) => _change(smallestUnit: unit),
      ),
    ],
  );

  bool _canBeSmallest(DurationUnit unit) {
    final compressAt = format.compressAt;
    if (unit == _week && !format.showWeeks) return false;
    return compressAt == null || compressAt.isLargerThan(unit);
  }

  void _change({
    bool? showLeadingZeros,
    bool? showWeeks,
    DurationUnit? Function()? compressAt,
    DurationUnit? smallestUnit,
  }) => onChanged(
    DurationFormat(
      showLeadingZeros: showLeadingZeros ?? format.showLeadingZeros,
      showWeeks: showWeeks ?? format.showWeeks,
      compressAt: compressAt == null ? format.compressAt : compressAt(),
      smallestUnit: smallestUnit ?? format.smallestUnit,
    ),
  );
}

class _UnitMenu extends StatelessWidget {
  const new({
    required this.label,
    required this.selected,
    required this.units,
    required this.onSelected,
  });

  final String label;
  final DurationUnit? selected;
  final List<DurationUnit?> units;
  final ValueChanged<DurationUnit?> onSelected;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 8,
    children: [
      Text(label),
      DropdownButton<DurationUnit?>(
        value: selected,
        items: [
          for (final unit in units)
            DropdownMenuItem(value: unit, child: Text(unit?.name ?? 'not set')),
        ],
        onChanged: onSelected,
      ),
    ],
  );
}
