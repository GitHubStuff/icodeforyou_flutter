// packages/ping_pong_arena/test/src/collisions/collision_counter_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:ping_pong_arena/src/collisions/collision_counter.dart'
    show CollisionCounter;

void main() {
  group('CollisionCounter', () {
    late CollisionCounter counter;

    setUp(() => counter = CollisionCounter());

    test('starts every ball at zero', () {
      expect(counter.countOf(907), 0);
    });

    test('a wall hit counts for that ball only', () {
      counter.hitWall(907);

      expect(counter.countOf(907), 1);
      expect(counter.countOf(12), 0);
    });

    test('a ball hit counts once for each of the two balls', () {
      counter.hitBall(907, 12);

      expect(counter.countOf(907), 1);
      expect(counter.countOf(12), 1);
      expect(counter.countOf(455), 0);
    });

    test('adds wall hits and ball hits together', () {
      counter
        ..hitWall(907)
        ..hitBall(907, 12)
        ..hitBall(455, 907);

      expect(counter.countOf(907), 3);
    });

    test('a contact that lasts several steps counts once', () {
      for (var step = 0; step < 5; step++) {
        counter
          ..hitWall(907)
          ..hitBall(12, 455)
          ..endStep();
      }

      expect(counter.countOf(907), 1);
      expect(counter.countOf(12), 1);
      expect(counter.countOf(455), 1);
    });

    test('a contact reported twice in one step counts once', () {
      counter
        ..hitWall(907)
        ..hitWall(907);

      expect(counter.countOf(907), 1);
    });

    test('the order of the two balls does not matter', () {
      counter
        ..hitBall(907, 12)
        ..endStep()
        ..hitBall(12, 907);

      expect(counter.countOf(907), 1);
      expect(counter.countOf(12), 1);
    });

    test('hitBall is true only when the contact begins', () {
      expect(counter.hitBall(907, 12), isTrue);
      expect(counter.hitBall(12, 907), isFalse, reason: 'same step');
      counter.endStep();
      expect(counter.hitBall(907, 12), isFalse, reason: 'still touching');
      expect(counter.hitBall(907, 455), isTrue, reason: 'another ball');

      counter
        ..endStep()
        ..endStep();
      expect(counter.hitBall(907, 12), isTrue, reason: 'touching again');
    });

    test('touching again after a step apart counts again', () {
      counter
        ..hitWall(907)
        ..hitBall(12, 455)
        ..endStep()
        ..endStep()
        ..hitWall(907)
        ..hitBall(12, 455);

      expect(counter.countOf(907), 2);
      expect(counter.countOf(12), 2);
      expect(counter.countOf(455), 2);
    });

    test('reset returns one ball to zero and leaves the others', () {
      counter
        ..hitBall(907, 12)
        ..reset(907);

      expect(counter.countOf(907), 0);
      expect(counter.countOf(12), 1);
    });

    test('reset ends contacts from this step and the last one', () {
      counter
        ..hitWall(907)
        ..hitBall(12, 907)
        ..endStep()
        ..hitBall(907, 455)
        ..reset(907)
        ..hitWall(907)
        ..hitBall(12, 907)
        ..hitBall(907, 455);

      expect(counter.countOf(907), 3);
    });

    test('reset leaves the contacts of other balls open', () {
      counter
        ..hitBall(12, 455)
        ..endStep()
        ..reset(907)
        ..hitBall(12, 455);

      expect(counter.countOf(12), 1);
    });
  });
}
