// packages/ping_pong_arena/lib/src/balls/ball_spec.dart

/// What the engine needs to know about a ball, without its looks.
class BallSpec {
  /// Creates the spec of the ball with the given [id].
  const BallSpec({
    required this.id,
    required this.radius,
    required this.speed,
    this.collisionLimit,
  }) : assert(radius > 0, 'radius must be positive'),
       assert(speed >= 0, 'speed must not be negative'),
       assert(
         collisionLimit == null || collisionLimit >= 1,
         'collisionLimit must be at least 1',
       );

  /// Identifies the ball; unique within the arena.
  final int id;

  /// Radius in logical pixels.
  final double radius;

  /// Speed in logical pixels per second.
  final double speed;

  /// Collisions before the ball leaves, or `null` for never.
  final int? collisionLimit;
}
