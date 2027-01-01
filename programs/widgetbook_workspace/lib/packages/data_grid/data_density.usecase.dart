// programs/widgetbook_workspace/lib/packages/data_grid/data_density.usecase.dart

import 'package:data_grid/data_grid.dart' show DataDensity, DataGrid;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/data_grid/class_stage.dart'
    show ClassStage, FactCard;

const List<Map<String, Object?>> _rows = [
  {'id': 1, 'name': 'Alfie'},
  {'id': 2, 'name': 'Bella'},
];

/// The same [DataGrid] in every [DataDensity], from dense to airy.
@widgetbook.UseCase(name: 'Gallery', type: DataDensity)
Widget buildDataDensityGallery(BuildContext context) => ClassStage(
  children: [
    for (final density in DataDensity.values) ...[
      Text(density.name),
      SizedBox(
        height: 220,
        child: DataGrid(data: _rows, density: density.toVisualDensity()),
      ),
    ],
  ],
);

/// The density that suits a window, which shrinks as the window grows.
@widgetbook.UseCase(name: 'forWindowWidth', type: DataDensity)
Widget buildDataDensityForWindowWidth(BuildContext context) {
  final width = context.knobs.double.slider(
    label: 'Window width',
    initialValue: 1000,
    min: 200,
    max: 2400,
  );
  final density = DataDensity.forWindowWidth(width);

  return ClassStage(
    children: [
      FactCard(
        title: 'DataDensity.forWindowWidth',
        facts: {
          'result': density.name,
          'toVisualDensity()': density.toVisualDensity(),
        },
      ),
    ],
  );
}
