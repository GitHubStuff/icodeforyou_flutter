// programs/widgetbook_workspace/lib/packages/dip_scale/dip_scale.usecase.dart
import 'package:dip_scale/dip_scale.dart' show DipScale, Spacing;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart';

/// One value of the scale and the name it goes by.
typedef _Step = ({String name, Spacing value});

/// The whole scale, smallest first.
const List<_Step> _steps = [
  (name: 'none', value: DipScale.none),
  (name: 'xs', value: DipScale.xs),
  (name: 'sm', value: DipScale.sm),
  (name: 'smd', value: DipScale.smd),
  (name: 'md', value: DipScale.md),
  (name: 'lg', value: DipScale.lg),
  (name: 'xl', value: DipScale.xl),
  (name: 'xxl', value: DipScale.xxl),
];

/// The display densities the scale promises whole pixels at.
const List<double> _densities = [1.5, 2, 3];

/// A card whose padding and gaps are each picked from the scale.
@UseCase(name: 'Interactive', type: DipScale)
Widget buildDipScaleInteractive(BuildContext context) {
  final padding = _stepKnob(context, label: 'Padding', initial: DipScale.md);
  final gap = _stepKnob(context, label: 'Gap', initial: DipScale.sm);

  return _Stage(
    child: _Padded(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: gap,
        children: const [_Block(), _Block(), _Block()],
      ),
    ),
  );
}

/// Every step drawn as a bar of its own length.
@UseCase(name: 'Scale Gallery', type: DipScale)
Widget buildDipScaleScaleGallery(BuildContext context) {
  return _Stage(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: DipScale.sm,
      children: [
        for (final step in _steps)
          Row(
            children: [
              Expanded(child: Text(_labelOf(step))),
              SizedBox(
                width: DipScale.xxl,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: _Bar(length: step.value),
                ),
              ),
            ],
          ),
      ],
    ),
  );
}

/// Every step as the padding around the same block.
@UseCase(name: 'Padding Gallery', type: DipScale)
Widget buildDipScalePaddingGallery(BuildContext context) {
  return _Stage(
    child: _CaptionedWrap(
      builder: (value) => _Padded(padding: value, child: const _Block()),
    ),
  );
}

/// Every step as the gap between the same two blocks.
@UseCase(name: 'Gap Gallery', type: DipScale)
Widget buildDipScaleGapGallery(BuildContext context) {
  return _Stage(
    child: _CaptionedWrap(
      builder: (value) => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: value,
        children: const [_Block(), _Block()],
      ),
    ),
  );
}

/// Every step in physical pixels; none of them needs rounding.
@UseCase(name: 'Density Table', type: DipScale)
Widget buildDipScaleDensityTable(BuildContext context) {
  return _Stage(
    child: DataTable(
      columnSpacing: DipScale.lg,
      columns: [
        const DataColumn(label: Text('Step')),
        for (final density in _densities)
          DataColumn(label: Text('${density}x'), numeric: true),
      ],
      rows: [
        for (final step in _steps)
          DataRow(
            cells: [
              DataCell(Text(_labelOf(step))),
              for (final density in _densities)
                DataCell(Text('${step.value * density}')),
            ],
          ),
      ],
    ),
  );
}

String _labelOf(_Step step) => '${step.name} (${step.value.toInt()})';

/// The value of a step picked by name.
Spacing _stepKnob(
  BuildContext context, {
  required String label,
  required Spacing initial,
}) {
  return context.knobs.object
      .dropdown<_Step>(
        label: label,
        options: _steps,
        initialOption: _steps.firstWhere((step) => step.value == initial),
        labelBuilder: _labelOf,
      )
      .value;
}

/// Backdrop that centers its child and scrolls when space runs out.
final class _Stage extends StatelessWidget {
  const _Stage({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(DipScale.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// What [builder] makes of every step, each above the step's name.
final class _CaptionedWrap extends StatelessWidget {
  const _CaptionedWrap({required this.builder});

  final Widget Function(Spacing value) builder;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: DipScale.xl,
      runSpacing: DipScale.xl,
      children: [
        for (final step in _steps)
          Column(
            mainAxisSize: MainAxisSize.min,
            spacing: DipScale.sm,
            children: [builder(step.value), Text(_labelOf(step))],
          ),
      ],
    );
  }
}

/// [child] inside [padding], with the padding tinted so that it shows.
final class _Padded extends StatelessWidget {
  const _Padded({required this.padding, required this.child});

  final Spacing padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(padding: EdgeInsets.all(padding), child: child),
    );
  }
}

/// A bar as long as the spacing it stands for.
final class _Bar extends StatelessWidget {
  const _Bar({required this.length});

  final Spacing length;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: length,
      height: DipScale.md,
      child: ColoredBox(color: Theme.of(context).colorScheme.primary),
    );
  }
}

/// A fixed-size block for the spacing to go around or between.
final class _Block extends StatelessWidget {
  const _Block();

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: DipScale.xxl,
      child: ColoredBox(color: Theme.of(context).colorScheme.primary),
    );
  }
}
