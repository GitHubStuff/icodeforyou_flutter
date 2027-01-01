// programs/widgetbook_workspace/lib/packages/length_colored_border_field/color_point_ramp.usecase.dart

import 'package:length_colored_border_field/length_colored_border_field.dart'
    show ColorPoint, ColorPointRamp;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/length_colored_border_field/class_stage.dart'
    show ClassStage;

const List<ColorPoint> _points = [
  ColorPoint(point: 0, color: Colors.green),
  ColorPoint(point: 10, color: Colors.orange),
  ColorPoint(point: 20, color: Colors.red),
];

/// The color that a [ColorPointRamp] gives for a length.
@widgetbook.UseCase(name: 'colorFor', type: ColorPointRamp)
Widget buildColorPointRampColorFor(BuildContext context) {
  final length = context.knobs.int.slider(
    label: 'Length',
    initialValue: 12,
    max: 30,
  );

  return ClassStage(
    children: [
      _Swatch(
        label: 'colorFor($length)',
        color: ColorPointRamp(_points).colorFor(length),
      ),
      const Divider(),
      for (final point in _points) _PointSwatch(point),
    ],
  );
}

/// A [ColorPoint], which starts a color at a length.
@widgetbook.UseCase(name: 'Interactive', type: ColorPoint)
Widget buildColorPointInteractive(BuildContext context) => ClassStage(
  children: [
    _PointSwatch(
      ColorPoint(
        point: context.knobs.int.slider(
          label: 'point',
          initialValue: 10,
          max: 100,
        ),
        color: context.knobs.color(label: 'color', initialValue: Colors.teal),
      ),
    ),
  ],
);

class _PointSwatch extends StatelessWidget {
  const new(this.point);

  final ColorPoint point;

  @override
  Widget build(BuildContext context) =>
      _Swatch(label: 'From ${point.point} on', color: point.color);
}

/// A [color] with its [label].
class _Swatch extends StatelessWidget {
  const new({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: CircleAvatar(backgroundColor: color),
    title: Text(label),
  );
}
