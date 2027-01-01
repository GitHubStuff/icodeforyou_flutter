// programs/widgetbook_workspace/lib/packages/infinite_scroll_picking_settings/class_stage.dart

import 'package:material_ui/material_ui.dart';

/// Scrolling backdrop shared by the use cases for the classes of
/// `infinite_scroll_picking_settings`.
///
/// Supplies the [Material] ancestor and a bounded width.
class ClassStage extends StatelessWidget {
  /// Creates a stage that lists [children] from top to bottom.
  const new({required this.children, super.key});

  /// What the use case shows.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: children,
          ),
        ),
      ),
    ),
  );
}

/// The members of an object and their values, under a [title].
class FactCard extends StatelessWidget {
  /// Creates a card that lists [facts].
  const new({required this.title, required this.facts, super.key});

  /// What the [facts] are about, such as a class name.
  final String title;

  /// Values by the member they came from.
  final Map<String, Object?> facts;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            Text(title, style: textTheme.titleMedium),
            for (final MapEntry(key: member, :value) in facts.entries)
              Text('$member: $value'),
          ],
        ),
      ),
    );
  }
}
