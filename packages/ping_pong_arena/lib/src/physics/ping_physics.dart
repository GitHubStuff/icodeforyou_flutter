// packages/ping_pong_arena/lib/src/physics/ping_physics.dart
import 'dart:ui' show Offset, Size;

import 'package:ping_pong_arena/src/balls/ball_state.dart' show BallState;

/// A ball after being tested against the arena walls.
typedef WallReflection = ({BallState ball, bool hitWall});

/// Two balls after being tested against each other.
typedef Collision = ({BallState first, BallState second, bool collided});

typedef _AxisReflection = ({double position, double velocity, bool hit});

/// The rules of motion: move, bounce off walls, bounce off another ball.
///
/// Pure and stateless. It reports each hit but does not count them, and
/// one contact can be reported on several steps in a row.
class PingPhysics {
  /// Creates the default physics rules.
  const PingPhysics();

  /// Advances [ball] along its velocity for [delta].
  BallState move(BallState ball, Duration delta) {
    final seconds = delta.inMicroseconds / Duration.microsecondsPerSecond;
    return ball.copyWith(center: ball.center + ball.velocity * seconds);
  }

  /// Keeps [ball] inside [bounds], reflecting its velocity on any
  /// wall it has crossed.
  ///
  /// Reflection is a mirror of the approach angle: the velocity
  /// component perpendicular to the wall is inverted and the ball is
  /// clamped back inside so it never tunnels out.
  WallReflection reflectOffWalls(BallState ball, Size bounds) {
    final x = _reflectAxis(
      position: ball.center.dx,
      velocity: ball.velocity.dx,
      radius: ball.radius,
      extent: bounds.width,
    );
    final y = _reflectAxis(
      position: ball.center.dy,
      velocity: ball.velocity.dy,
      radius: ball.radius,
      extent: bounds.height,
    );
    if (!x.hit && !y.hit) return (ball: ball, hitWall: false);

    return (
      ball: ball.copyWith(
        center: Offset(x.position, y.position),
        velocity: Offset(x.velocity, y.velocity),
      ),
      hitWall: true,
    );
  }

  /// Resolves a collision between [first] and [second], if any.
  ///
  /// Uses the classic equal-mass elastic response: the velocity
  /// components along the line between the centres are swapped. Each
  /// ball is then rescaled to its own fixed speed so a per-ball speed
  /// survives contact, and the pair is pushed apart so they no longer
  /// overlap on the next frame.
  ///
  /// A ball whose swapped velocity comes out as zero (it hit a ball
  /// that has no motion along the collision line head-on) is
  /// reflected instead, as if it had struck a wall.
  Collision resolveCollision(BallState first, BallState second) {
    final delta = second.center - first.center;
    final distance = delta.distance;
    final overlap = first.radius + second.radius - distance;
    if (overlap <= 0) {
      return (first: first, second: second, collided: false);
    }

    final normal = distance == 0 ? const Offset(1, 0) : delta / distance;

    final firstAlongNormal = _dot(first.velocity, normal);
    final secondAlongNormal = _dot(second.velocity, normal);
    final exchange = normal * (secondAlongNormal - firstAlongNormal);

    final push = normal * (overlap / 2);

    return (
      first: first.copyWith(
        center: first.center - push,
        velocity: _atOwnSpeed(first.velocity + exchange, first),
      ),
      second: second.copyWith(
        center: second.center + push,
        velocity: _atOwnSpeed(second.velocity - exchange, second),
      ),
      collided: true,
    );
  }

  _AxisReflection _reflectAxis({
    required double position,
    required double velocity,
    required double radius,
    required double extent,
  }) {
    if (position - radius < 0) {
      return (position: radius, velocity: velocity.abs(), hit: true);
    }
    if (position + radius > extent) {
      return (position: extent - radius, velocity: -velocity.abs(), hit: true);
    }
    return (position: position, velocity: velocity, hit: false);
  }

  Offset _atOwnSpeed(Offset velocity, BallState ball) {
    final magnitude = velocity.distance;
    if (magnitude == 0) return -ball.velocity;
    return velocity / magnitude * ball.speed;
  }

  double _dot(Offset a, Offset b) => a.dx * b.dx + a.dy * b.dy;
}
