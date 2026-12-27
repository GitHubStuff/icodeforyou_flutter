// packages/ping_pong_arena/lib/src/exit/fade_exit.dart
import 'package:flutter/widgets.dart';
import 'package:ping_pong_arena/src/exit/exit_animation.dart'
    show ExitAnimation;

/// Quickly fades the ball out where it is, without any movement.
class FadeExit implements ExitAnimation {
  /// Creates a quick fade.
  const FadeExit();

  @override
  Duration get duration => const Duration(milliseconds: 150);

  @override
  Widget build(BuildContext context, Animation<double> progress, Widget child) {
    return FadeTransition(opacity: ReverseAnimation(progress), child: child);
  }
}
