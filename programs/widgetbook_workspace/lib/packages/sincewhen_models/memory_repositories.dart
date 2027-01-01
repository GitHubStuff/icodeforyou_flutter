// programs/widgetbook_workspace/lib/packages/sincewhen_models/memory_repositories.dart

import 'package:sincewhen_models/sincewhen_models.dart'
    show
        GlossaryItem,
        GlossaryRepository,
        SinceWhenItem,
        SinceWhenRepository,
        TagItem,
        TagRepository;
import 'package:widgetbook_workspace/packages/sincewhen_models/memory_store.dart'
    show MemoryStore;

/// A [GlossaryRepository] without a database.
final class MemoryGlossaryRepository implements GlossaryRepository {
  final MemoryStore<GlossaryItem> _store = MemoryStore(idOf: (item) => item.id);

  /// Ends the streams. Nothing else may be called afterwards.
  Future<void> close() => _store.close();

  @override
  Future<List<GlossaryItem>> allItems() async => _store.items;

  @override
  Stream<List<GlossaryItem>> watchAllItems() => _store.watch();

  @override
  Future<Set<int>> allColorArgbValues() async => {
    for (final item in _store.items) item.colorArgb,
  };

  @override
  Future<GlossaryItem?> itemByTag(String tag) async =>
      _store.items.where((item) => item.tag == tag).firstOrNull;

  @override
  Future<GlossaryItem?> itemWithColor(int colorArgb) async =>
      _store.items.where((item) => item.colorArgb == colorArgb).firstOrNull;

  @override
  Future<int> itemCount() async => _store.items.length;

  @override
  Stream<int> watchItemCount() => _store.watch().map((items) => items.length);

  /// Throws an [Exception] when the tag, color or description is taken, as
  /// a database with unique columns does.
  @override
  Future<GlossaryItem> insertItem(GlossaryItem item) async {
    final isTaken = _store.items.any(
      (other) =>
          other.tag == item.tag ||
          other.colorArgb == item.colorArgb ||
          other.descr == item.descr,
    );
    if (isTaken) throw Exception('Tag, color and description must be unique');
    return _store.add(item.copyWith(id: _store.nextId()));
  }

  @override
  Future<bool> updateItem(GlossaryItem item) async => _store.replace(item);

  @override
  Future<bool> deleteItem(GlossaryItem item) async => _store.remove(item);
}

/// A [SinceWhenRepository] without a database.
final class MemorySinceWhenRepository implements SinceWhenRepository {
  final MemoryStore<SinceWhenItem> _store = MemoryStore(
    idOf: (item) => item.id,
  );

  /// Ends the streams. Nothing else may be called afterwards.
  Future<void> close() => _store.close();

  @override
  Future<List<SinceWhenItem>> allItems() async => _store.items;

  @override
  Stream<List<SinceWhenItem>> watchAllItems() => _store.watch();

  @override
  Future<SinceWhenItem?> itemByCreatedTimestamp(int createdTimestamp) async =>
      _store.items
          .where((item) => item.createdTimestamp == createdTimestamp)
          .firstOrNull;

  @override
  Future<int> itemCount() async => _store.items.length;

  @override
  Stream<int> watchItemCount() => _store.watch().map((items) => items.length);

  @override
  Future<SinceWhenItem> insertItem(SinceWhenItem item) async =>
      _store.add(item.copyWith(id: _store.nextId()));

  @override
  Future<bool> updateItem(SinceWhenItem item) async => _store.replace(item);

  @override
  Future<bool> deleteItem(SinceWhenItem item) async => _store.remove(item);
}

/// A [TagRepository] without a database.
final class MemoryTagRepository implements TagRepository {
  final MemoryStore<TagItem> _store = MemoryStore(idOf: (item) => item.id);

  /// Ends the streams. Nothing else may be called afterwards.
  Future<void> close() => _store.close();

  @override
  Future<List<TagItem>> allItems() async => _store.items;

  @override
  Stream<List<TagItem>> watchAllItems() => _store.watch();

  @override
  Future<List<TagItem>> itemsForRecord(int recordTimestamp) async =>
      _ofRecord(_store.items, recordTimestamp);

  @override
  Stream<List<TagItem>> watchItemsForRecord(int recordTimestamp) =>
      _store.watch().map((items) => _ofRecord(items, recordTimestamp));

  @override
  Future<List<TagItem>> itemsForGlossary(int glossaryTimestamp) async => [
    for (final item in _store.items)
      if (item.glossaryTimestamp == glossaryTimestamp) item,
  ];

  @override
  Future<int> itemCount() async => _store.items.length;

  @override
  Stream<int> watchItemCount() => _store.watch().map((items) => items.length);

  @override
  Future<TagItem> insertItem(TagItem item) async =>
      _store.add(item.copyWith(id: _store.nextId()));

  @override
  Future<bool> deleteItem(TagItem item) async => _store.remove(item);

  static List<TagItem> _ofRecord(List<TagItem> items, int recordTimestamp) => [
    for (final item in items)
      if (item.recordTimestamp == recordTimestamp) item,
  ];
}
