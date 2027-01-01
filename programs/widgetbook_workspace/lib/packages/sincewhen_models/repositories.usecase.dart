// programs/widgetbook_workspace/lib/packages/sincewhen_models/repositories.usecase.dart

import 'dart:async' show unawaited;

import 'package:material_ui/material_ui.dart';
import 'package:sincewhen_models/sincewhen_models.dart'
    show
        GlossaryItem,
        GlossaryRepository,
        SinceWhenItem,
        SinceWhenRepository,
        TagItem,
        TagRepository;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/sincewhen_models/class_stage.dart'
    show ClassStage, FactCard;
import 'package:widgetbook_workspace/packages/sincewhen_models/memory_repositories.dart'
    show
        MemoryGlossaryRepository,
        MemorySinceWhenRepository,
        MemoryTagRepository;

/// The [GlossaryRepository] contract, kept by an in-memory version.
@widgetbook.UseCase(name: 'In Memory', type: GlossaryRepository)
Widget buildGlossaryRepositoryInMemory(BuildContext context) =>
    const _GlossaryDemo();

/// The [SinceWhenRepository] contract, kept by an in-memory version.
@widgetbook.UseCase(name: 'In Memory', type: SinceWhenRepository)
Widget buildSinceWhenRepositoryInMemory(BuildContext context) =>
    const _SinceWhenDemo();

/// The [TagRepository] contract, kept by an in-memory version.
@widgetbook.UseCase(name: 'In Memory', type: TagRepository)
Widget buildTagRepositoryInMemory(BuildContext context) => const _TagDemo();

class _GlossaryDemo extends StatefulWidget {
  const new();

  @override
  State<_GlossaryDemo> createState() => _GlossaryDemoState();
}

class _GlossaryDemoState extends State<_GlossaryDemo> {
  final MemoryGlossaryRepository _repository = MemoryGlossaryRepository();

  @override
  void dispose() {
    unawaited(_repository.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _RepositoryView<GlossaryItem>(
    watch: _repository.watchAllItems,
    onInsert: (number) => _repository.insertItem(
      GlossaryItem(
        id: 0,
        createdTimestamp: number,
        tag: 'Tag $number',
        colorArgb: Colors.primaries[number % Colors.primaries.length]
            .withValues(blue: number / 1000)
            .toARGB32(),
        descr: 'Description $number',
      ),
    ),
    onUpdate: (item) =>
        _repository.updateItem(item.copyWith(tag: '${item.tag}!')),
    onDelete: _repository.deleteItem,
  );
}

class _SinceWhenDemo extends StatefulWidget {
  const new();

  @override
  State<_SinceWhenDemo> createState() => _SinceWhenDemoState();
}

class _SinceWhenDemoState extends State<_SinceWhenDemo> {
  final MemorySinceWhenRepository _repository = MemorySinceWhenRepository();

  @override
  void dispose() {
    unawaited(_repository.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _RepositoryView<SinceWhenItem>(
    watch: _repository.watchAllItems,
    onInsert: (number) => _repository.insertItem(
      SinceWhenItem(
        id: 0,
        createdTimestamp: number,
        reviewedTimestamp: number,
        editedTimestamp: number,
        sequenceNumber: 0,
        content: 'Record $number',
      ),
    ),
    onUpdate: (item) =>
        _repository.updateItem(item.copyWith(content: '${item.content}!')),
    onDelete: _repository.deleteItem,
  );
}

class _TagDemo extends StatefulWidget {
  const new();

  @override
  State<_TagDemo> createState() => _TagDemoState();
}

class _TagDemoState extends State<_TagDemo> {
  final MemoryTagRepository _repository = MemoryTagRepository();

  @override
  void dispose() {
    unawaited(_repository.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _RepositoryView<TagItem>(
    watch: _repository.watchAllItems,
    onInsert: (number) => _repository.insertItem(
      TagItem(id: 0, recordTimestamp: number, glossaryTimestamp: number),
    ),
    onDelete: _repository.deleteItem,
  );
}

/// The items of a repository, with buttons to change them.
class _RepositoryView<T extends Object> extends StatefulWidget {
  const new({
    required this.watch,
    required this.onInsert,
    required this.onDelete,
    this.onUpdate,
  });

  final Stream<List<T>> Function() watch;

  /// Inserts item number `number`.
  final Future<T> Function(int number) onInsert;

  /// Changes an item, or `null` when the repository cannot do so.
  final Future<bool> Function(T item)? onUpdate;

  final Future<bool> Function(T item) onDelete;

  @override
  State<_RepositoryView<T>> createState() => _RepositoryViewState<T>();
}

class _RepositoryViewState<T extends Object> extends State<_RepositoryView<T>> {
  /// Created once: a new stream on every build would start the list afresh.
  late final Stream<List<T>> _items = widget.watch();

  int _lastNumber = 0;

  @override
  Widget build(BuildContext context) => StreamBuilder<List<T>>(
    stream: _items,
    builder: (context, snapshot) {
      final items = snapshot.data ?? const [];
      final update = widget.onUpdate;

      return ClassStage(
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton(
                onPressed: () => widget.onInsert(++_lastNumber),
                child: const Text('insertItem'),
              ),
              if (update != null)
                FilledButton.tonal(
                  onPressed: items.isEmpty ? null : () => update(items.last),
                  child: const Text('updateItem'),
                ),
              OutlinedButton(
                onPressed: items.isEmpty
                    ? null
                    : () => widget.onDelete(items.last),
                child: const Text('deleteItem'),
              ),
            ],
          ),
          FactCard(
            title: 'watchAllItems: ${items.length}',
            facts: {
              for (final (index, item) in items.indexed) '${index + 1}': item,
            },
          ),
        ],
      );
    },
  );
}
