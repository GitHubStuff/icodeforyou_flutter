// programs/widgetbook_workspace/lib/packages/settings_widget/settings_content.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:settings_widget/settings_widget.dart'
    show AppSettingsEntry, SettingsContent, SettingsDirection, SettingsWidget;
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/settings_widget/class_stage.dart'
    show ClassStage;

const List<AppSettingsEntry> _entries = [
  _TextEntry('Account'),
  _TextEntry('Notifications'),
  _TextEntry('About'),
];

/// [SettingsContent] by itself, without the sheet around it.
@widgetbook.UseCase(name: 'Interactive', type: SettingsContent)
Widget buildSettingsContentInteractive(BuildContext context) {
  final title = context.knobs.string(label: 'Title', initialValue: 'Settings');
  final hasDismiss = context.knobs.boolean(
    label: 'Has a dismiss button',
    initialValue: true,
  );

  return Material(
    child: SettingsContent(
      title: Text(title),
      entries: _entries,
      onDismiss: hasDismiss ? () {} : null,
    ),
  );
}

/// An [AppSettingsEntry] of one's own: an icon, a text and a chevron.
@widgetbook.UseCase(name: 'Custom', type: AppSettingsEntry)
Widget buildAppSettingsEntryCustom(BuildContext context) =>
    const ClassStage(children: _entries);

/// A button for every [SettingsDirection] the settings can slide in from.
@widgetbook.UseCase(name: 'Values', type: SettingsDirection)
Widget buildSettingsDirectionValues(BuildContext context) => ClassStage(
  children: [
    for (final direction in SettingsDirection.values)
      FilledButton(
        onPressed: () => SettingsWidget.show(
          context,
          direction: direction,
          entries: _entries,
        ),
        child: Text('Open from the ${direction.name}'),
      ),
  ],
);

final class _TextEntry extends AppSettingsEntry {
  const new(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: const Icon(Icons.settings),
    title: Text(label),
    trailing: const Icon(Icons.chevron_right),
  );
}
