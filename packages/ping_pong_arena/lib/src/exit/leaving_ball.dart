// packages/ping_pong_arena/lib/src/exit/leaving_ball.dart
import 'dart:async' show unawaited;

import 'package:flutter/widgets.dart';
import 'package:ping_pong_arena/src/exit/exit_animation.dart'
    show ExitAnimation;

/// Plays the exit of a ball once, then reports that it is gone.
///
/// The ball can no longer be tapped and is hidden from screen readers.
class LeavingBall extends StatefulWidget {
  /// Creates a ball that starts to leave as soon as it is shown.
  const LeavingBall({
    required this.exit,
    required this.onGone,
    required this.child,
    super.key,
  });

  /// How the ball leaves. A change during the exit has no effect.
  final ExitAnimation exit;

  /// Called when the exit has finished; not if it is cut short.
  final VoidCallback onGone;

  /// The ball.
  final Widget child;

  @override
  State<LeavingBall> createState() => _LeavingBallState();
}

class _LeavingBallState extends State<LeavingBall>
    with SingleTickerProviderStateMixin {
  late final ExitAnimation _exit = widget.exit;

  /// Keeps its duration under reduced motion, which would otherwise cut it
  /// to almost nothing: the arena chooses a calmer exit instead.
  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: _exit.duration,
    animationBehavior: AnimationBehavior.preserve,
  );

  @override
  void initState() {
    super.initState();
    unawaited(_progress.forward().whenComplete(_reportGone));
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  void _reportGone() {
    if (mounted) widget.onGone();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: IgnorePointer(child: _exit.build(context, _progress, widget.child)),
  );
}
