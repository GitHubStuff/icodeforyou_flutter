// programs/widgetbook_workspace/lib/packages/sincewhen_drift_framework/drift_glossary_repository.usecase.dart

import 'dart:async' show unawaited;

import 'package:material_ui/material_ui.dart';
import 'package:sincewhen_models/sincewhen_models.dart'
    show GlossaryItem, GlossaryItemExt;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/sincewhen_drift_framework/glossary_session.dart'
    show GlossarySession;
import 'package:widgetbook_workspace/packages/sincewhen_drift_framework/glossary_session_web.dart'
    if (dart.library.io) 'glossary_session_native.dart'
    show openGlossarySession;

/// Anchor widget for the `DriftGlossaryRepository` use case.
///
/// Naming the repository itself would import Drift, which does not compile
/// for the web.
class DriftGlossaryRepositoryShowcase extends StatefulWidget {
  /// Creates the showcase with an empty glossary.
  const new({super.key});

  @override
  State<DriftGlossaryRepositoryShowcase> createState() =>
      _DriftGlossaryRepositoryShowcaseState();
}

/// Adds, edits and deletes the entries of an in-memory glossary.
///
/// The list follows the database by itself, through `watchAllItems`.
@widgetbook.UseCase(name: 'In Memory', type: DriftGlossaryRepositoryShowcase)
Widget buildDriftGlossaryRepositoryInMemory(BuildContext context) =>
    const DriftGlossaryRepositoryShowcase();

class _DriftGlossaryRepositoryShowcaseState
    extends State<DriftGlossaryRepositoryShowcase> {
  final GlossarySession? _session = openGlossarySession();

  @override
  void dispose() {
    unawaited(_session?.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = _session;

    return Scaffold(
      body: session == null
          ? const Center(child: Text('Not available on the web'))
          : _GlossaryEditor(session: session),
    );
  }
}

/// The entries of a [session], with a button to add one.
class _GlossaryEditor extends StatefulWidget {
  const new({required this.session});

  final GlossarySession session;

  @override
  State<_GlossaryEditor> createState() => _GlossaryEditorState();
}

class _GlossaryEditorState extends State<_GlossaryEditor> {
  /// Created once: a new stream on every build would start the list afresh.
  late final Stream<List<GlossaryItem>> _items = widget.session.repository
      .watchAllItems();

  /// Numbers the entries, whose tags and timestamps must be unique.
  int _lastNumber = 0;

  Future<void> _add() async {
    final number = ++_lastNumber;
    final colorArgb = await widget.session.unusedColor();
    await widget.session.repository.insertItem(
      GlossaryItem(
        // The database assigns the real id.
        id: 0,
        createdTimestamp: number,
        tag: 'Tag $number',
        colorArgb: colorArgb,
        descr: 'Description of tag $number',
      ),
    );
  }

  Future<void> _recolor(GlossaryItem item) async {
    final colorArgb = await widget.session.unusedColor();
    await widget.session.repository.updateItem(
      item.copyWith(colorArgb: colorArgb),
    );
  }

  Future<void> _delete(GlossaryItem item) =>
      widget.session.repository.deleteItem(item);

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton(onPressed: _add, child: const Text('Add entry')),
      ),
      Expanded(
        child: StreamBuilder<List<GlossaryItem>>(
          stream: _items,
          builder: (context, snapshot) {
            final items = snapshot.data ?? const [];
            if (items.isEmpty) {
              return const Center(child: Text('The glossary is empty'));
            }
            return ListView(
              children: [
                for (final item in items)
                  _GlossaryTile(
                    item: item,
                    onRecolor: () => _recolor(item),
                    onDelete: () => _delete(item),
                  ),
              ],
            );
          },
        ),
      ),
    ],
  );
}

/// One entry, with buttons to give it another color or delete it.
class _GlossaryTile extends StatelessWidget {
  const new({
    required this.item,
    required this.onRecolor,
    required this.onDelete,
  });

  final GlossaryItem item;
  final VoidCallback onRecolor;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: CircleAvatar(backgroundColor: item.color),
    title: Text(item.tag),
    subtitle: Text('id ${item.id}: ${item.descr}'),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: onRecolor,
          tooltip: 'Change color',
          icon: const Icon(Icons.palette),
        ),
        IconButton(
          onPressed: onDelete,
          tooltip: 'Delete',
          icon: const Icon(Icons.delete),
        ),
      ],
    ),
  );
}
