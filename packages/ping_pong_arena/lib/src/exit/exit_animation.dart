// packages/ping_pong_arena/lib/src/exit/exit_animation.dart
import 'package:flutter/widgets.dart';

/// How a ball leaves the arena.
///
/// Implement it to replace the default shrink with any other effect. The
/// ball is out of play before the animation starts, and an animation that
/// has started always finishes.
abstract interface class ExitAnimation {
  /// How long the exit takes. Zero removes the ball at once.
  Duration get duration;

  /// Builds the leaving [child].
  ///
  /// [progress] runs from 0, the whole ball, to 1, nothing left.
  Widget build(BuildContext context, Animation<double> progress, Widget child);
}
