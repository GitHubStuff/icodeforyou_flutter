// packages/ping_pong_arena/lib/src/exit/shrink_exit.dart
import 'package:flutter/widgets.dart';
import 'package:ping_pong_arena/src/exit/exit_animation.dart'
    show ExitAnimation;

/// Shrinks the ball about its center until nothing is left.
class ShrinkExit implements ExitAnimation {
  /// Creates a shrink that takes [duration] and follows [curve].
  const ShrinkExit({
    this.duration = defaultDuration,
    this.curve = Curves.easeIn,
  });

  /// How long the shrink takes unless overridden.
  static const Duration defaultDuration = Duration(milliseconds: 500);

  @override
  final Duration duration;

  /// The curve of the shrink.
  final Curve curve;

  @override
  Widget build(BuildContext context, Animation<double> progress, Widget child) {
    return ScaleTransition(
      scale: progress.drive(
        Tween<double>(begin: 1, end: 0).chain(CurveTween(curve: curve)),
      ),
      child: child,
    );
  }
}
