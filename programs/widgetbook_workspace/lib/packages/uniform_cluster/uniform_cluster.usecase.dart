// programs/widgetbook_workspace/lib/packages/uniform_cluster/uniform_cluster.usecase.dart

import 'package:dip_scale/dip_scale.dart' show DipScale;
import 'package:material_ui/material_ui.dart';
import 'package:uniform_cluster/uniform_cluster.dart' show UniformCluster;
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// Labels of clearly different lengths, so that the sizing shows.
const List<String> _labels = [
  'OK',
  'Maybe later',
  'Remind me',
  'Never',
  'Ask again',
];

/// [UniformCluster] with knobs for its axis, spacing and number of children.
@widgetbook.UseCase(name: 'Interactive', type: UniformCluster)
Widget buildUniformClusterInteractive(BuildContext context) {
  final axis = context.knobs.object.segmented<Axis>(
    label: 'Axis',
    options: Axis.values,
    initialOption: Axis.vertical,
    labelBuilder: (axis) => axis.name,
  );
  final spacing = context.knobs.double.slider(
    label: 'Spacing',
    initialValue: DipScale.sm,
    min: 0,
    max: 48,
  );
  final count = context.knobs.int.slider(
    label: 'Children',
    initialValue: 3,
    min: 1,
    max: _labels.length,
  );

  return Material(
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: UniformCluster(
          axis: axis,
          spacing: spacing,
          children: [
            for (final label in _labels.take(count)) _Cell(label: label),
          ],
        ),
      ),
    ),
  );
}

/// A colored box around a [label], which shows the width it was given.
class _Cell extends StatelessWidget {
  const new({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Theme.of(context).colorScheme.primaryContainer,
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: Text(label, textAlign: TextAlign.center),
    ),
  );
}
