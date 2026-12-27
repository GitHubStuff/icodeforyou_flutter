// packages/ping_pong_arena/lib/src/collisions/collision_counter.dart

/// Counts the collisions of each ball, by id.
///
/// Wall hits and ball hits add to the same count. Report every hit of a
/// step, then call [endStep]. A contact that is reported on several steps
/// in a row counts once, when it begins.
class CollisionCounter {
  final Map<int, int> _counts = {};

  Set<_Contact> _lastStep = {};
  Set<_Contact> _thisStep = {};

  /// The collisions of ball [id] since it was last [reset].
  int countOf(int id) => _counts[id] ?? 0;

  /// Reports that ball [id] is against a wall in this step.
  void hitWall(int id) {
    if (_begins((id, null))) _increment(id);
  }

  /// Reports that balls [first] and [second] touch in this step.
  ///
  /// Returns whether this is a new contact, rather than one that is
  /// still going on. The order of the two ids does not matter.
  bool hitBall(int first, int second) {
    final contact = first < second ? (first, second) : (second, first);
    if (!_begins(contact)) return false;
    _increment(first);
    _increment(second);
    return true;
  }

  /// Ends the step: a contact that was not reported in it is over.
  void endStep() {
    _lastStep = _thisStep;
    _thisStep = {};
  }

  /// Sets the count of ball [id] to zero and ends its contacts.
  void reset(int id) {
    bool involves(_Contact contact) => contact.$1 == id || contact.$2 == id;

    _counts.remove(id);
    _lastStep.removeWhere(involves);
    _thisStep.removeWhere(involves);
  }

  /// Records [contact] and returns whether it is a new one.
  bool _begins(_Contact contact) =>
      _thisStep.add(contact) && !_lastStep.contains(contact);

  void _increment(int id) => _counts[id] = countOf(id) + 1;
}

/// A ball against another ball, lower id first, or against a wall (`null`).
typedef _Contact = (int, int?);
