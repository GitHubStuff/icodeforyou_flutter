// programs/widgetbook_workspace/lib/packages/three_d_sphere/quadrant.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:three_d_sphere/three_d_sphere.dart' show Quadrant, ThreeDSphere;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/three_d_sphere/class_stage.dart'
    show ClassStage;

/// A sphere lit from every [Quadrant].
@widgetbook.UseCase(name: 'Gallery', type: Quadrant)
Widget buildQuadrantGallery(BuildContext context) => ClassStage(
  children: [
    Wrap(
      alignment: WrapAlignment.center,
      spacing: 24,
      runSpacing: 24,
      children: [
        for (final quadrant in Quadrant.values)
          Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              ThreeDSphere(
                width: 88,
                height: 88,
                color: Colors.blue,
                lightSource: quadrant,
              ),
              Text(quadrant.name),
            ],
          ),
      ],
    ),
  ],
);
