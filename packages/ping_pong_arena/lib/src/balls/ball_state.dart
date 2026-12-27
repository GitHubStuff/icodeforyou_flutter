// packages/ping_pong_arena/lib/src/balls/ball_state.dart
import 'dart:ui' show Offset;

import 'package:equatable/equatable.dart' show Equatable;

/// Where one ball is, and how it is moving, at one moment.
///
/// Immutable: a move produces a new state through [copyWith]. Positions are
/// in logical pixels from the top left of the arena.
class BallState extends Equatable {
  /// Creates the state of the ball with the given [id].
  const BallState({
    required this.id,
    required this.radius,
    required this.speed,
    required this.center,
    required this.velocity,
  }) : assert(radius > 0, 'radius must be positive'),
       assert(speed >= 0, 'speed must not be negative');

  /// The id of the ball this state belongs to.
  final int id;

  /// Radius in logical pixels.
  final double radius;

  /// The ball's own speed in logical pixels per second.
  ///
  /// Fixed for the ball, while the direction of [velocity] changes.
  final double speed;

  /// Position of the ball's center.
  final Offset center;

  /// Direction and pace of travel, in logical pixels per second.
  final Offset velocity;

  /// Returns the same ball with a new [center], [velocity] or both.
  BallState copyWith({Offset? center, Offset? velocity}) => BallState(
    id: id,
    radius: radius,
    speed: speed,
    center: center ?? this.center,
    velocity: velocity ?? this.velocity,
  );

  @override
  List<Object?> get props => [id, radius, speed, center, velocity];
}
