// packages/ping_pong_arena/lib/src/balls/ball_queue.dart
import 'dart:collection' show UnmodifiableSetView;

/// The waiting order of balls, by id.
///
/// First in, first out, unless an id is added as the first. An id waits at
/// most once.
class BallQueue {
  final Set<int> _ids = {};

  /// The waiting ids, next one first.
  ///
  /// A read-only live view: it reflects later changes to the queue.
  late final Set<int> ids = UnmodifiableSetView(_ids);

  /// Puts [id] at the back of the queue, or at the front if [first].
  ///
  /// Returns `false`, and leaves the order alone, if [id] already waits.
  bool add(int id, {bool first = false}) {
    if (!_ids.add(id)) return false;
    if (first) _moveToFront(id);
    return true;
  }

  /// Takes [id] out of the queue, wherever it is.
  ///
  /// Returns `false` if [id] was not waiting.
  bool remove(int id) => _ids.remove(id);

  /// Empties the queue.
  void clear() => _ids.clear();

  void _moveToFront(int id) {
    final others = _ids.difference({id});
    _ids
      ..clear()
      ..add(id)
      ..addAll(others);
  }
}
