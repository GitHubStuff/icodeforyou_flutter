// packages/ping_pong_arena/lib/src/balls/ping_pong_ball.dart
import 'package:flutter/widgets.dart';
import 'package:haptic_intensity/haptic_intensity.dart' show HapticIntensity;
import 'package:ping_pong_arena/src/balls/haptics_switch.dart'
    show HapticsSwitch;
import 'package:ping_pong_arena/src/exit/exit_animation.dart'
    show ExitAnimation;
import 'package:ping_pong_arena/src/sounds/arena_sound.dart' show ArenaSound;

/// A circular ball for use inside a ping pong arena.
///
/// Wraps any widget. The ball is responsible for its own shape: [child]
/// is drawn over a fill of [color], clipped to a circle of [radius] and
/// framed by a 2px border in [border]. The arena's physics use the same
/// [radius], so the visual and the hit circle always agree.
///
/// The ball also owns its tap, so [child] can be purely visual. A ball
/// with an [onTap] fires [haptic], then calls [onTap], and is announced
/// as a button by screen readers. A [child] that handles taps itself, as
/// a button does, wins the tap and the ball never sees it.
///
/// When the ball leaves, the arena plays its [exitAnimation] and its
/// [exitSound].
class PingPongBall extends StatelessWidget {
  /// Creates a ball of the given [radius] showing [child].
  ///
  /// [id] identifies the ball and should be unique within its arena.
  /// [speed] overrides the arena's speed for this ball only.
  /// [onTap] makes the ball tappable; leave it `null` for a passive ball,
  /// which never fires [haptic]. [collisionLimit] must be at least 1;
  /// leave it `null` for a ball that collisions never remove.
  /// [exitAnimation] overrides the arena's exit for this ball only.
  /// [exitSound] is silent unless given.
  const PingPongBall({
    required this.id,
    required this.radius,
    required this.child,
    required this.border,
    required this.color,
    this.speed,
    this.collisionLimit,
    this.onTap,
    this.haptic = HapticIntensity.none,
    this.exitAnimation,
    this.exitSound,
    super.key,
  }) : assert(radius > 0, 'radius must be positive'),
       assert(speed == null || speed >= 0, 'speed must not be negative'),
       assert(
         collisionLimit == null || collisionLimit >= 1,
         'collisionLimit must be at least 1',
       );

  /// Width of the circular border in logical pixels.
  static const double borderWidth = 2;

  /// Identifies the ball, whatever its place in the arena or its queue.
  final int id;

  /// Radius of the ball in logical pixels.
  final double radius;

  /// The content shown inside the circle.
  final Widget child;

  /// Colour of the circular border.
  final Color border;

  /// Colour that fills the circle behind [child].
  final Color color;

  /// Per-ball speed in logical pixels per second, or `null` to use the
  /// arena's speed.
  final double? speed;

  /// How many collisions the ball takes before it leaves, or `null`
  /// for no limit.
  ///
  /// Wall hits and ball hits both count. The ball only holds the number;
  /// it does not count.
  final int? collisionLimit;

  /// Called when the ball is tapped, or `null` for a passive ball.
  final VoidCallback? onTap;

  /// Haptic fired just before [onTap] is called, unless the arena has
  /// haptics turned off.
  final HapticIntensity haptic;

  /// How the ball leaves the arena, or `null` to use the arena's.
  final ExitAnimation? exitAnimation;

  /// The sound for when the ball starts to leave, or `null` for none.
  final ArenaSound? exitSound;

  /// The ball's diameter in logical pixels.
  double get diameter => radius * 2;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: onTap != null,
      child: SizedBox.square(
        dimension: diameter,
        child: GestureDetector(
          onTap: onTap == null ? null : () => _tap(context),
          child: _BallFrame(border: border, color: color, child: child),
        ),
      ),
    );
  }

  void _tap(BuildContext context) {
    final allowed = HapticsSwitch.isOnAt(context)
        ? haptic
        : HapticIntensity.none;
    allowed.wrap(onTap)?.call();
  }
}

/// Draws the circle: [color] behind [child], [border] in front of it.
///
/// The circular decoration also limits hit testing to the circle, so the
/// corners of the ball's square ignore taps.
class _BallFrame extends StatelessWidget {
  const _BallFrame({
    required this.border,
    required this.color,
    required this.child,
  });

  final Color border;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    position: DecorationPosition.foreground,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: border, width: PingPongBall.borderWidth),
    ),
    child: ClipOval(
      child: ColoredBox(color: color, child: child),
    ),
  );
}
