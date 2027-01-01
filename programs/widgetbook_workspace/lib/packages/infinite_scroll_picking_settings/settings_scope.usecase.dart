// programs/widgetbook_workspace/lib/packages/infinite_scroll_picking_settings/settings_scope.usecase.dart

import 'package:infinite_scroll_picking_settings/infinite_scroll_picking_settings.dart'
    show PickerVisualSettings, SettingsHolder, SettingsScope;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/infinite_scroll_picking_settings/class_stage.dart'
    show ClassStage, FactCard;

/// Widgets below a [SettingsScope]: `watch` follows a change, `of` does not.
@widgetbook.UseCase(name: 'Interactive', type: SettingsScope)
Widget buildSettingsScopeInteractive(BuildContext context) => _HolderDemo(
  builder: (holder) => SettingsScope(
    holder: holder,
    child: const Column(
      spacing: 16,
      children: [_WatchingCard(), _ReadingCard()],
    ),
  ),
);

/// A [SettingsHolder], which tells its listeners about every new value.
@widgetbook.UseCase(name: 'Interactive', type: SettingsHolder)
Widget buildSettingsHolderInteractive(BuildContext context) => _HolderDemo(
  builder: (holder) => ListenableBuilder(
    listenable: holder,
    builder: (context, _) => FactCard(
      title: 'SettingsHolder',
      facts: {'value.startingIndex': holder.value.startingIndex},
    ),
  ),
);

/// Owns a holder, and the button that updates it.
class _HolderDemo extends StatefulWidget {
  const new({required this.builder});

  final Widget Function(SettingsHolder holder) builder;

  @override
  State<_HolderDemo> createState() => _HolderDemoState();
}

class _HolderDemoState extends State<_HolderDemo> {
  final SettingsHolder _holder = SettingsHolder(const PickerVisualSettings());

  @override
  void dispose() {
    _holder.dispose();
    super.dispose();
  }

  void _update() => _holder.update(
    _holder.value.copyWith(startingIndex: _holder.value.startingIndex + 1),
  );

  @override
  Widget build(BuildContext context) => ClassStage(
    children: [
      FilledButton(onPressed: _update, child: const Text('update')),
      widget.builder(_holder),
    ],
  );
}

/// Rebuilds whenever the settings change.
class _WatchingCard extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => FactCard(
    title: 'SettingsScope.watch',
    facts: {'startingIndex': SettingsScope.watch(context).startingIndex},
  );
}

/// Keeps the value it was built with.
class _ReadingCard extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => FactCard(
    title: 'SettingsScope.of',
    facts: {'startingIndex': SettingsScope.of(context).value.startingIndex},
  );
}
