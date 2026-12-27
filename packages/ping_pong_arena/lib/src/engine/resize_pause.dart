// packages/ping_pong_arena/lib/src/engine/resize_pause.dart

/// Holds the balls still while the arena is being resized.
///
/// Nothing reports the end of a window drag, so the pause is over once the
/// size has not changed for [resizeSettleTime].
class ResizePause {
  /// How long the size must stay the same. Change it here to tune it.
  static const Duration resizeSettleTime = Duration(milliseconds: 250);

  Duration _remaining = Duration.zero;

  /// Whether the size changed too recently to carry on.
  bool get isActive => _remaining > Duration.zero;

  /// Starts the pause again, because the size has changed.
  void restart() => _remaining = resizeSettleTime;

  /// Takes off the time that has passed.
  void advance(Duration elapsed) => _remaining -= elapsed;
}
