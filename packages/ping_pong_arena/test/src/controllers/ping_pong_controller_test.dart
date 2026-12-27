// packages/ping_pong_arena/test/src/controllers/ping_pong_controller_test.dart

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ping_pong_arena/ping_pong_arena.dart'
    show ArenaRules, PingPongBall, PingPongController;
import 'package:ping_pong_arena/src/balls/ball_state.dart' show BallState;

void main() {
  const frame = Duration(milliseconds: 10);
  late PingPongController controller;
  late int notified;

  /// Builds a controller for an arena that holds one ball at a time.
  void build({double speed = 120}) {
    notified = 0;
    controller = PingPongController(
      rules: ArenaRules(maxBalls: 1, speed: speed),
    )..addListener(() => notified++);
    controller.engine.resize(const Size(400, 400));
  }

  PingPongBall ball(int id, {double radius = 20, double? speed, int? limit}) =>
      PingPongBall(
        id: id,
        radius: radius,
        speed: speed,
        collisionLimit: limit,
        border: const Color(0xFF000000),
        color: const Color(0xFFFFFFFF),
        child: const SizedBox.shrink(),
      );

  BallState bouncing() => controller.engine.inPlay.single;

  setUp(build);
  tearDown(() => controller.dispose());

  group('PingPongController', () {
    test('works without rules', () {
      final plain = PingPongController();
      addTearDown(plain.dispose);
      plain
        ..add(ball(1))
        ..start();

      expect(plain.isRunning, isTrue);
    });

    group('add', () {
      test('queues the ball and keeps its widget', () {
        final added = ball(907, radius: 30);
        controller
          ..add(added)
          ..start();
        controller.engine.step(frame);

        expect(bouncing().id, 907);
        expect(bouncing().radius, 30);
        expect(controller.ballOf(907), same(added));
      });

      test('puts a ball at the back, or at the front if first', () {
        controller
          ..add(ball(1))
          ..add(ball(2))
          ..add(ball(3), first: true)
          ..start();
        controller.engine.step(frame);

        expect(bouncing().id, 3);
      });

      test('refuses an id that is there and keeps the first ball', () {
        final original = ball(1);
        controller.add(original);
        notified = 0;

        expect(() => controller.add(ball(1)), throwsArgumentError);
        expect(controller.ballOf(1), same(original));
        expect(notified, 0);
      });

      test('notifies', () {
        controller.add(ball(1));

        expect(notified, 1);
      });
    });

    group('speed', () {
      test("is the arena's for a ball without its own", () {
        controller.dispose();
        build(speed: 60);
        controller
          ..add(ball(1))
          ..start();
        controller.engine.step(frame);

        expect(bouncing().speed, 60);
      });

      test("is the ball's own if it has one", () {
        controller
          ..add(ball(1, speed: 200))
          ..start();
        controller.engine.step(frame);

        expect(bouncing().speed, 200);
      });
    });

    test('a ball leaves at its own collision limit', () {
      controller
        ..add(ball(1, speed: 1000, limit: 1))
        ..start();
      for (var step = 0; step < 100; step++) {
        controller.engine.step(frame);
      }

      expect(controller.engine.inPlay, isEmpty);
      expect(controller.engine.leaving.single.id, 1);
    });

    group('update', () {
      test('replaces the widget and changes the bouncing ball', () {
        controller
          ..add(ball(1))
          ..start();
        controller.engine.step(frame);
        notified = 0;
        final edited = ball(1, radius: 35, speed: 50);
        controller.update(edited);

        expect(controller.ballOf(1), same(edited));
        expect(bouncing().radius, 35);
        expect(bouncing().speed, 50);
        expect(notified, 1);
      });

      test('refuses a ball that is not there', () {
        expect(() => controller.update(ball(1)), throwsArgumentError);
        expect(notified, 0);
      });
    });

    test('requeue sends out a bouncing ball only', () {
      controller
        ..add(ball(1))
        ..start();
      expect(controller.requeue(1), isFalse);

      controller.engine.step(frame);
      expect(controller.requeue(1), isTrue);
      expect(controller.engine.leaving.single.id, 1);
    });

    test('start, stop and resume notify when something changes', () {
      expect(controller.isRunning, isFalse);
      expect(controller.stop(), isFalse);
      expect(controller.resume(), isFalse);
      expect(notified, 0);

      controller.start();
      expect(controller.isRunning, isTrue);
      expect(notified, 1);

      expect(controller.stop(), isTrue);
      expect(controller.isRunning, isFalse);
      expect(notified, 2);

      expect(controller.stop(), isFalse, reason: 'already stopped');
      expect(notified, 2);

      expect(controller.resume(), isTrue);
      expect(controller.isRunning, isTrue);
      expect(notified, 3);
    });

    test('knows whether it was started and has balls', () {
      expect(controller.hasStarted, isFalse);
      expect(controller.isEmpty, isTrue);

      controller
        ..add(ball(1))
        ..start()
        ..stop();
      expect(controller.hasStarted, isTrue);
      expect(controller.isEmpty, isFalse);
    });

    test('does not notify when the balls move', () {
      controller
        ..add(ball(1))
        ..start();
      notified = 0;
      controller.engine
        ..step(frame)
        ..step(frame);

      expect(notified, 0);
    });

    test('dispose also disposes the engine', () {
      final other = PingPongController()..dispose();

      expect(() => other.engine.addListener(() {}), throwsFlutterError);
    });
  });
}
