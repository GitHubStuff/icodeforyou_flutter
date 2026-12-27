// packages/ping_pong_arena/test/src/balls/ball_spec_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:ping_pong_arena/src/balls/ball_spec.dart' show BallSpec;

void main() {
  BallSpec spec({double radius = 20, double speed = 120, int? limit}) =>
      BallSpec(id: 907, radius: radius, speed: speed, collisionLimit: limit);

  group('BallSpec', () {
    test('keeps the values it is given', () {
      final ball = spec(limit: 3);

      expect(ball.id, 907);
      expect(ball.radius, 20);
      expect(ball.speed, 120);
      expect(ball.collisionLimit, 3);
    });

    test('has no collision limit by default', () {
      expect(spec().collisionLimit, isNull);
    });

    test('rejects values that make no sense', () {
      expect(() => spec(radius: 0), throwsAssertionError);
      expect(() => spec(speed: -1), throwsAssertionError);
      expect(() => spec(limit: 0), throwsAssertionError);
    });
  });
}
