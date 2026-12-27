// packages/ping_pong_arena/lib/src/exit/exit_timer.dart

/// Tells when too long has passed since any ball left the arena.
///
/// It owns no clock: the time that passes is given to [advance]. It does
/// not choose or remove a ball.
class ExitTimer {
  /// Creates a timer that is up after [limit].
  ExitTimer({this.limit = defaultLimit})
    : assert(limit > Duration.zero, 'limit must be positive');

  /// The time limit unless overridden.
  static const Duration defaultLimit = Duration(minutes: 5);

  /// How long the arena may go without a ball leaving.
  final Duration limit;

  Duration _elapsed = Duration.zero;

  /// Whether [limit] has passed since the last [reset].
  bool get isUp => _elapsed >= limit;

  /// Adds the time that has passed.
  void advance(Duration elapsed) => _elapsed += elapsed;

  /// Starts again from the full [limit], because a ball has left.
  void reset() => _elapsed = Duration.zero;
}
