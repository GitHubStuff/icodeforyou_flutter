// packages/ping_pong_arena/lib/src/entry/entry_timer.dart
import 'package:ping_pong_arena/src/entry/entry_wait.dart' show EntryWait;

/// Tells when the wait before the next ball is over.
///
/// It is up from the beginning, so that the first ball need not wait. It
/// owns no clock: the time that passes is given to [advance].
class EntryTimer {
  /// Creates a timer that takes each wait from an [EntryWait].
  EntryTimer(this._wait);

  final EntryWait _wait;

  Duration _remaining = Duration.zero;

  /// Whether the next ball may come in.
  bool get isUp => _remaining <= Duration.zero;

  /// Takes off the time that has passed.
  void advance(Duration elapsed) => _remaining -= elapsed;

  /// Starts a new random wait.
  void restart() => _remaining = _wait.next();

  /// Ends the wait, as in the beginning.
  void clear() => _remaining = Duration.zero;
}
