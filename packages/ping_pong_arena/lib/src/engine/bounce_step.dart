// packages/ping_pong_arena/lib/src/engine/bounce_step.dart
import 'dart:ui' show Size;

import 'package:ping_pong_arena/src/balls/ball_state.dart' show BallState;
import 'package:ping_pong_arena/src/collisions/collision_counter.dart'
    show CollisionCounter;
import 'package:ping_pong_arena/src/physics/ping_physics.dart' show PingPhysics;

/// Moves all balls by one step and has their collisions counted.
class BounceStep {
  /// Creates a step that reports every hit to the given counter.
  const BounceStep(this._counter);

  static const PingPhysics _physics = PingPhysics();

  final CollisionCounter _counter;

  /// Replaces each of the [balls], by id, with its state after [elapsed].
  ///
  /// Every ball ends inside [bounds]. Returns how many pairs of balls have
  /// just begun to touch.
  int run(Map<int, BallState> balls, Size bounds, Duration elapsed) {
    balls.updateAll((_, ball) => _physics.move(ball, elapsed));
    final newContacts = _bounceOffEachOther(balls);
    _bounceOffWalls(balls, bounds);
    _counter.endStep();
    return newContacts;
  }

  int _bounceOffEachOther(Map<int, BallState> balls) {
    final ids = balls.keys.toList();
    var newContacts = 0;
    for (var i = 0; i < ids.length; i++) {
      for (var j = i + 1; j < ids.length; j++) {
        final (first, second) = (ids[i], ids[j]);
        final result = _physics.resolveCollision(balls[first]!, balls[second]!);
        if (!result.collided) continue;
        balls[first] = result.first;
        balls[second] = result.second;
        if (_counter.hitBall(first, second)) newContacts++;
      }
    }
    return newContacts;
  }

  void _bounceOffWalls(Map<int, BallState> balls, Size bounds) {
    balls.updateAll((id, ball) {
      final result = _physics.reflectOffWalls(ball, bounds);
      if (result.hitWall) _counter.hitWall(id);
      return result.ball;
    });
  }
}
