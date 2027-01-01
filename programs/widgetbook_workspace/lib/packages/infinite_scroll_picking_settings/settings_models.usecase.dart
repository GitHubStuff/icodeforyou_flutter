// programs/widgetbook_workspace/lib/packages/infinite_scroll_picking_settings/settings_models.usecase.dart

import 'package:infinite_scroll_picking/infinite_scroll_picking.dart'
    show InfiniteScrollPicker;
import 'package:infinite_scroll_picking_settings/infinite_scroll_picking_settings.dart'
    show
        PickerVisualSettings,
        PickerVisualSettingsMapper,
        WheelConfigMapper,
        WheelSettings,
        WheelSettingsMapper;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/infinite_scroll_picking_settings/class_stage.dart'
    show ClassStage, FactCard;

/// [PickerVisualSettings] changed with knobs, shown as a picker and as JSON.
@widgetbook.UseCase(name: 'Interactive', type: PickerVisualSettings)
Widget buildPickerVisualSettingsInteractive(BuildContext context) {
  final settings = PickerVisualSettings(
    startingIndex: context.knobs.int.slider(
      label: 'startingIndex',
      initialValue: 3,
      max: 9,
    ),
    frameBorderRadius: context.knobs.double.slider(
      label: 'frameBorderRadius',
      initialValue: 8,
      max: 24,
    ),
  );

  return ClassStage(
    children: [
      _PickerPreview(settings),
      FactCard(title: 'toJson()', facts: settings.toJson()),
      Text(
        'Survives fromJson: '
        '${PickerVisualSettings.fromJson(settings.toJson()) == settings}',
      ),
    ],
  );
}

/// [WheelSettings] changed with knobs, shown as a picker and as JSON.
@widgetbook.UseCase(name: 'Interactive', type: WheelSettings)
Widget buildWheelSettingsInteractive(BuildContext context) {
  final wheel = WheelSettings(
    wheelWidth: context.knobs.double.slider(
      label: 'wheelWidth',
      initialValue: 56,
      min: 30,
      max: 120,
    ),
    wheelHeight: context.knobs.double.slider(
      label: 'wheelHeight',
      initialValue: 80,
      min: 40,
      max: 160,
    ),
    showBorder: context.knobs.boolean(label: 'showBorder', initialValue: true),
  );

  return ClassStage(
    children: [
      _PickerPreview(PickerVisualSettings(wheel: wheel)),
      FactCard(title: 'toJson()', facts: wheel.toJson()),
    ],
  );
}

/// Anchor widget for the mappers, because an extension cannot be a use
/// case's type.
class SettingsMappersShowcase extends StatelessWidget {
  /// Creates the showcase.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    const wheel = WheelSettings(wheelWidth: 72, wheelHeight: 90);
    const settings = PickerVisualSettings(wheel: wheel, startingIndex: 4);
    final wheelConfig = WheelSettingsMapper(wheel).toWheelConfig();
    final pickerConfig = PickerVisualSettingsMapper(settings)
        .toPickerConfig<int, String>(items: _items, pickerId: 'mapped');

    return ClassStage(
      children: [
        FactCard(
          title: 'WheelSettingsMapper.toWheelConfig',
          facts: {
            'wheelWidth': wheelConfig.wheelWidth,
            'wheelHeight': wheelConfig.wheelHeight,
          },
        ),
        FactCard(
          title: 'WheelConfigMapper.toWheelSettings',
          facts: {
            'equals the original':
                WheelConfigMapper(wheelConfig).toWheelSettings() == wheel,
          },
        ),
        FactCard(
          title: 'PickerVisualSettingsMapper.toPickerConfig',
          facts: {
            'items': pickerConfig.items.length,
            'pickerId': pickerConfig.pickerId,
            'startingIndex': pickerConfig.startingIndex,
          },
        ),
      ],
    );
  }
}

/// Settings turned into the configs of `infinite_scroll_picking`, and back.
@widgetbook.UseCase(name: 'Mappers', type: SettingsMappersShowcase)
Widget buildSettingsMappers(BuildContext context) =>
    const SettingsMappersShowcase();

final List<int> _items = List.unmodifiable([
  for (var item = 0; item < 10; item++) item,
]);

/// A picker that looks the way [settings] say.
class _PickerPreview extends StatelessWidget {
  const new(this.settings);

  final PickerVisualSettings settings;

  @override
  Widget build(BuildContext context) => InfiniteScrollPicker<int, String>(
    // The starting index only counts when the picker is created.
    key: ValueKey(settings),
    config: settings.toPickerConfig(items: _items, pickerId: 'preview'),
    label: const Text('Preview'),
    itemBuilder: (item, _) => Text('$item'),
    onItemSelected: (_, _) {},
  );
}
