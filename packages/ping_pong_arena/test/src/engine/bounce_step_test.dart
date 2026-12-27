// packages/ping_pong_arena/test/src/engine/bounce_step_test.dart

import 'dart:ui' show Offset, Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:ping_pong_arena/src/balls/ball_state.dart' show BallState;
import 'package:ping_pong_arena/src/collisions/collision_counter.dart'
    show CollisionCounter;
import 'package:ping_pong_arena/src/engine/bounce_step.dart' show BounceStep;

void main() {
  const bounds = Size(400, 400);
  const tenth = Duration(milliseconds: 100);

  BallState ball(int id, Offset center, Offset velocity) => BallState(
    id: id,
    radius: 20,
    speed: velocity.distance,
    center: center,
    velocity: velocity,
  );

  group('BounceStep', () {
    late CollisionCounter counter;
    late BounceStep bounce;

    int run(Map<int, BallState> balls) => bounce.run(balls, bounds, tenth);

    setUp(() {
      counter = CollisionCounter();
      bounce = BounceStep(counter);
    });

    test('moves every ball and counts nothing without a hit', () {
      final balls = {
        1: ball(1, const Offset(100, 100), const Offset(100, 0)),
        2: ball(2, const Offset(300, 300), const Offset(0, -50)),
      };

      expect(run(balls), 0);
      expect(balls[1]!.center, const Offset(110, 100));
      expect(balls[2]!.center, const Offset(300, 295));
      expect(counter.countOf(1), 0);
    });

    test('bounces a ball off a wall, which is not a new contact', () {
      final balls = {1: ball(1, const Offset(25, 100), const Offset(-100, 0))};

      expect(run(balls), 0);
      expect(balls[1]!.center, const Offset(20, 100));
      expect(balls[1]!.velocity, const Offset(100, 0));
      expect(counter.countOf(1), 1);
    });

    test('bounces two balls off each other as one new contact', () {
      final balls = {
        1: ball(1, const Offset(180, 200), const Offset(100, 0)),
        2: ball(2, const Offset(225, 200), const Offset(-100, 0)),
      };

      expect(run(balls), 1);
      expect(balls[1]!.velocity, const Offset(-100, 0));
      expect(balls[2]!.velocity, const Offset(100, 0));
      expect(counter.countOf(1), 1);
      expect(counter.countOf(2), 1);
    });

    test('a contact that lasts is new only once', () {
      // The fast ball keeps running into the slow one ahead of it.
      Map<int, BallState> overlapping() => {
        1: ball(1, const Offset(180, 200), const Offset(100, 0)),
        2: ball(2, const Offset(200, 200), const Offset(10, 0)),
      };

      expect(run(overlapping()), 1);
      expect(run(overlapping()), 0);
      expect(counter.countOf(1), 1);
    });

    test('leaves a ball inside even when another pushes it at a wall', () {
      final balls = {
        1: ball(1, const Offset(20, 200), Offset.zero),
        2: ball(2, const Offset(60, 200), const Offset(-100, 0)),
      };
      run(balls);

      expect(balls[1]!.center.dx, 20);
    });
  });
}
