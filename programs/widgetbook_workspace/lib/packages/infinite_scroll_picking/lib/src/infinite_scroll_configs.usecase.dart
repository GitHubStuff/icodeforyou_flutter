// programs/widgetbook_workspace/lib/packages/infinite_scroll_picking/lib/src/infinite_scroll_configs.usecase.dart

import 'package:infinite_scroll_picking/infinite_scroll_picking.dart'
    show
        InfiniteScrollPicker,
        InfiniteScrollPickerConfig,
        InfiniteScrollWheelConfig;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/infinite_scroll_picking/class_stage.dart'
    show ClassStage;

final InfiniteScrollPickerConfig<String, String> _config =
    InfiniteScrollPickerConfig(
      items: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
      pickerId: 'weekday',
      startingIndex: 2,
    );

/// The frame around the wheel, which [InfiniteScrollPickerConfig] sets.
@widgetbook.UseCase(name: 'Frame', type: InfiniteScrollPickerConfig)
Widget buildInfiniteScrollPickerConfigFrame(BuildContext context) =>
    _ConfigDemo(
      _config.copyWith(
        frameBorderRadius: _slider(
          context,
          label: 'frameBorderRadius',
          initialValue: 8,
          max: 32,
        ),
        frameHorizontalPadding: _slider(
          context,
          label: 'frameHorizontalPadding',
          initialValue: 12,
          max: 48,
        ),
        frameVerticalPadding: _slider(
          context,
          label: 'frameVerticalPadding',
          initialValue: 6,
          max: 48,
        ),
      ),
    );

/// The wheel itself, which [InfiniteScrollWheelConfig] sets.
@widgetbook.UseCase(name: 'Wheel', type: InfiniteScrollWheelConfig)
Widget buildInfiniteScrollWheelConfigWheel(BuildContext context) => _ConfigDemo(
  _config.copyWith(
    wheelConfig: InfiniteScrollWheelConfig(
      wheelWidth: _slider(
        context,
        label: 'wheelWidth',
        initialValue: 80,
        min: 40,
        max: 200,
      ),
      wheelHeight: _slider(
        context,
        label: 'wheelHeight',
        initialValue: 100,
        min: 40,
        max: 240,
      ),
      dividerThickness: _slider(
        context,
        label: 'dividerThickness',
        initialValue: 1,
        max: 8,
      ),
      dividerInset: _slider(
        context,
        label: 'dividerInset',
        initialValue: 4,
        max: 16,
      ),
      perspectiveDiameter: _slider(
        context,
        label: 'perspectiveDiameter',
        initialValue: 1.2,
        min: 0.8,
        max: 2,
      ),
      magnification: _slider(
        context,
        label: 'magnification',
        initialValue: 1.25,
        min: 1,
        max: 2,
      ),
      showBorder: context.knobs.boolean(
        label: 'showBorder',
        initialValue: true,
      ),
    ),
  ),
);

double _slider(
  BuildContext context, {
  required String label,
  required double initialValue,
  required double max,
  double min = 0,
}) => context.knobs.double.slider(
  label: label,
  initialValue: initialValue,
  min: min,
  max: max,
);

/// The picker that [config] describes.
class _ConfigDemo extends StatelessWidget {
  const new(this.config);

  final InfiniteScrollPickerConfig<String, String> config;

  @override
  Widget build(BuildContext context) => ClassStage(
    children: [
      InfiniteScrollPicker<String, String>(
        config: config,
        label: const Text('Weekday'),
        itemBuilder: (item, _) => Text(item),
        onItemSelected: (_, _) {},
      ),
    ],
  );
}
