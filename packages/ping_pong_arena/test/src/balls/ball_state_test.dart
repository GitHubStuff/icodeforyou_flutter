// packages/ping_pong_arena/test/src/balls/ball_state_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:ping_pong_arena/src/balls/ball_state.dart' show BallState;

void main() {
  group('BallState', () {
    BallState state({
      int id = 907,
      double radius = 12,
      double speed = 50,
      Offset center = const Offset(20, 30),
      Offset velocity = const Offset(30, 40),
    }) => BallState(
      id: id,
      radius: radius,
      speed: speed,
      center: center,
      velocity: velocity,
    );

    test('exposes its fields', () {
      final ball = state();

      expect(ball.id, 907);
      expect(ball.radius, 12);
      expect(ball.speed, 50);
      expect(ball.center, const Offset(20, 30));
      expect(ball.velocity, const Offset(30, 40));
    });

    test('rejects a radius that is not positive', () {
      expect(() => state(radius: 0), throwsAssertionError);
      expect(() => state(radius: -1), throwsAssertionError);
    });

    test('rejects a negative speed and accepts zero', () {
      expect(() => state(speed: -1), throwsAssertionError);
      expect(state(speed: 0).speed, 0);
    });

    test('copyWith changes only the center', () {
      expect(
        state().copyWith(center: const Offset(1, 2)),
        state(center: const Offset(1, 2)),
      );
    });

    test('copyWith changes only the velocity', () {
      expect(
        state().copyWith(velocity: const Offset(-30, 40)),
        state(velocity: const Offset(-30, 40)),
      );
    });

    test('copyWith without arguments is equal to the original', () {
      expect(state().copyWith(), state());
    });

    test('is equal only when every field is equal', () {
      expect(state(), state());
      expect(state().hashCode, state().hashCode);
      expect(state(), isNot(state(id: 12)));
      expect(state(), isNot(state(radius: 13)));
      expect(state(), isNot(state(speed: 51)));
      expect(state(), isNot(state(center: Offset.zero)));
      expect(state(), isNot(state(velocity: Offset.zero)));
    });
  });
}
