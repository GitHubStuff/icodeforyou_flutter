// programs/widgetbook_workspace/lib/packages/sliders/horizontal_slider.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:sliders/sliders.dart' show Constants, HorizontalSlider;
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/sliders/class_stage.dart'
    show ClassStage;

/// [HorizontalSlider] with knobs for its range, its steps and its color.
@widgetbook.UseCase(name: 'Interactive', type: HorizontalSlider)
Widget buildHorizontalSliderInteractive(BuildContext context) => _SliderDemo(
  max: context.knobs.double.slider(
    label: 'max',
    initialValue: 10,
    min: 1,
    max: 100,
  ),
  divisions: context.knobs.intOrNull.slider(
    label: 'divisions',
    initialValue: 10,
    min: 1,
    max: 50,
  ),
  color: context.knobs.colorOrNull(label: 'color'),
  isEnabled: context.knobs.boolean(label: 'Enabled', initialValue: true),
);

/// The sizes in [Constants], drawn to scale.
@widgetbook.UseCase(name: 'Constants', type: Constants)
Widget buildSlidersConstants(BuildContext context) => const ClassStage(
  children: [
    Icon(Icons.add_circle, size: Constants.iconSize),
    Text('iconSize: ${Constants.iconSize}'),
    SizedBox(width: Constants.sliderWidth, child: HorizontalSlider(value: 0.5)),
    Text('sliderWidth: ${Constants.sliderWidth}'),
  ],
);

/// Keeps the value of a slider.
class _SliderDemo extends StatefulWidget {
  const new({
    required this.max,
    required this.divisions,
    required this.color,
    required this.isEnabled,
  });

  final double max;
  final int? divisions;
  final Color? color;
  final bool isEnabled;

  @override
  State<_SliderDemo> createState() => _SliderDemoState();
}

class _SliderDemoState extends State<_SliderDemo> {
  double _value = 0;

  void _change(double value) => setState(() => _value = value);

  @override
  Widget build(BuildContext context) => ClassStage(
    children: [
      HorizontalSlider(
        value: _value,
        max: widget.max,
        divisions: widget.divisions,
        color: widget.color,
        onChanged: widget.isEnabled ? _change : null,
      ),
      // The slider clamps a value that a smaller max left out of range.
      Text('Value: ${_value.clamp(0, widget.max).toStringAsFixed(2)}'),
    ],
  );
}
