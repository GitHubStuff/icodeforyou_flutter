// programs/widgetbook_workspace/lib/packages/dual_selection/dual_selection_enum.usecase.dart

import 'package:dual_selection/dual_selection.dart'
    show Defaults, DualSelection, DualSelectionEnum;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/dual_selection/class_stage.dart'
    show ClassStage, FactCard;

/// A [DualSelection] opened on each [DualSelectionEnum].
@widgetbook.UseCase(name: 'Values', type: DualSelectionEnum)
Widget buildDualSelectionEnumValues(BuildContext context) => ClassStage(
  children: [
    for (final selection in DualSelectionEnum.values) ...[
      Text('DualSelectionEnum.${selection.name}'),
      _SampleSelection(selection),
    ],
  ],
);

/// The [Defaults], and the [DualSelection] they give.
@widgetbook.UseCase(name: 'Constants', type: Defaults)
Widget buildDefaultsConstants(BuildContext context) => ClassStage(
  children: [
    FactCard(
      title: 'Defaults',
      facts: {
        'kFirstSelection': Defaults.kFirstSelection.name,
        'kFadeDuration': Defaults.kFadeDuration,
        'kCornerRadius': Defaults.kCornerRadius,
        'kHaptic': Defaults.kHaptic.name,
        'kBorderWidth': Defaults.kBorderWidth,
        'kHeaderHeight': Defaults.kHeaderHeight,
        'kBodyHeight': Defaults.kBodyHeight,
        'kWidth': Defaults.kWidth,
      },
    ),
    const _SampleSelection(Defaults.kFirstSelection),
  ],
);

/// A [DualSelection] that leaves everything but [selection] to [Defaults].
class _SampleSelection extends StatelessWidget {
  const new(this.selection);

  final DualSelectionEnum selection;

  @override
  Widget build(BuildContext context) => DualSelection(
    first: const Text('First'),
    second: const Text('Second'),
    firstChild: const Center(child: Text('First body')),
    secondChild: const Center(child: Text('Second body')),
    borderColor: Theme.of(context).colorScheme.outline,
    selection: selection,
  );
}
