// programs/widgetbook_workspace/lib/packages/sincewhen_models/memory_store.dart

import 'dart:async' show StreamController;

/// Items kept in memory, for the repositories of the use cases.
final class MemoryStore<T> {
  /// Creates an empty store that tells items apart by [idOf].
  new({required this.idOf});

  /// Returns the id of an item.
  final int Function(T item) idOf;

  final List<T> _items = [];
  final StreamController<void> _changes = StreamController.broadcast();

  int _lastId = 0;

  /// An id that no item has had yet.
  int nextId() => ++_lastId;

  /// The items, in the order they were added.
  List<T> get items => List.unmodifiable(_items);

  /// The items now, and again after every change.
  Stream<List<T>> watch() async* {
    yield items;
    yield* _changes.stream.map((_) => items);
  }

  /// Adds [item] and returns it.
  T add(T item) {
    _items.add(item);
    _changes.add(null);
    return item;
  }

  /// Puts [item] in the place of the one with the same id.
  ///
  /// Returns whether there was one.
  bool replace(T item) {
    final index = _indexOf(item);
    if (index < 0) return false;
    _items[index] = item;
    _changes.add(null);
    return true;
  }

  /// Removes the item with the id of [item].
  ///
  /// Returns whether there was one.
  bool remove(T item) {
    final index = _indexOf(item);
    if (index < 0) return false;
    _items.removeAt(index);
    _changes.add(null);
    return true;
  }

  /// Ends every [watch].
  Future<void> close() => _changes.close();

  int _indexOf(T item) =>
      _items.indexWhere((other) => idOf(other) == idOf(item));
}
