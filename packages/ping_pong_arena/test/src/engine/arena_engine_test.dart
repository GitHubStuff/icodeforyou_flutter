// packages/ping_pong_arena/test/src/engine/arena_engine_test.dart

import 'dart:math' show Random;
import 'dart:ui' show Offset, Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:ping_pong_arena/src/balls/ball_spec.dart' show BallSpec;
import 'package:ping_pong_arena/src/balls/ball_state.dart' show BallState;
import 'package:ping_pong_arena/src/engine/arena_engine.dart' show ArenaEngine;
import 'package:ping_pong_arena/src/settings/arena_rules.dart' show ArenaRules;

const _size = Size(400, 400);
const _frame = Duration(milliseconds: 10);
const _wait = Duration(seconds: 1);

/// Directions, as the random value that leads to them.
const _right = 0.0;
const _left = 0.5;

void main() {
  late ArenaEngine engine;
  late List<int> leaving;
  late List<int> tooBig;
  late int hits;

  /// Builds an engine whose entries draw from [script]: x, y, direction and
  /// wait. Every wait lasts one second.
  void build({
    int? maxBalls,
    int spotTries = 1,
    Duration exitLimit = const Duration(minutes: 5),
    List<double> script = const [],
    Size? size = _size,
  }) {
    leaving = [];
    tooBig = [];
    hits = 0;
    engine =
        ArenaEngine(
            rules: ArenaRules(
              maxBalls: maxBalls,
              shortestWait: _wait,
              longestWait: _wait,
              spotTries: spotTries,
              exitLimit: exitLimit,
            ),
            random: _Script(script),
          )
          ..onBallLeaving = leaving.add
          ..onBallTooBig = tooBig.add
          ..onBallsHit = () => hits++;
    if (size != null) engine.resize(size);
  }

  BallSpec ball(int id, {double radius = 20, double speed = 0, int? limit}) =>
      BallSpec(id: id, radius: radius, speed: speed, collisionLimit: limit);

  List<int> idsOf(Iterable<BallState> balls) => [for (final b in balls) b.id];
  List<int> inPlay() => idsOf(engine.inPlay);
  BallState state(int id) => engine.inPlay.firstWhere((b) => b.id == id);

  /// Steps through [time] frame by frame.
  void run(Duration time) {
    for (var t = Duration.zero; t < time; t += _frame) {
      engine.step(_frame);
    }
  }

  tearDown(() => engine.dispose());

  group('entries', () {
    test('nothing comes in before start', () {
      build();
      engine.add(ball(1));
      run(_wait);

      expect(engine.isRunning, isFalse);
      expect(engine.hasStarted, isFalse);
      expect(inPlay(), isEmpty);
    });

    test('nothing comes in before the arena has a size', () {
      build(size: null);
      engine
        ..add(ball(1))
        ..start()
        ..step(_frame);
      expect(inPlay(), isEmpty);

      engine
        ..resize(Size.zero)
        ..step(_frame);
      expect(inPlay(), isEmpty);

      engine
        ..resize(_size)
        ..step(_frame);
      expect(inPlay(), [1], reason: 'the first size needs no pause');
    });

    test('the first ball comes in at once, the next after the wait', () {
      build(script: [0, 0, _right, 0, 1, 1, _left, 0]);
      engine
        ..add(ball(1, speed: 100))
        ..add(ball(2, speed: 50))
        ..start()
        ..step(_frame);
      expect(inPlay(), [1]);
      expect(state(1).center, const Offset(20, 20));
      expect(state(1).velocity, const Offset(100, 0));

      run(_wait - _frame);
      expect(inPlay(), [1]);

      engine.step(_frame);
      expect(inPlay(), [1, 2]);
      expect(state(2).center, const Offset(380, 380));
    });

    test('a ball added as first goes before the waiting ones', () {
      build(maxBalls: 1);
      engine
        ..add(ball(1))
        ..add(ball(2))
        ..add(ball(3), first: true)
        ..start()
        ..step(_frame);

      expect(inPlay(), [3]);
    });

    test('a ball can be added while the others bounce', () {
      build(script: [0, 0, 0, 0, 1, 1, 0, 0]);
      engine
        ..add(ball(1))
        ..start();
      run(_wait * 2);
      engine
        ..add(ball(2))
        ..step(_frame);

      expect(inPlay(), [1, 2]);
    });

    test('an id that is already there is refused', () {
      build();
      engine.add(ball(1));

      expect(() => engine.add(ball(1)), throwsArgumentError);
    });

    test('no more than the maximum come in, leaving balls included', () {
      build(maxBalls: 1);
      engine
        ..add(ball(1))
        ..add(ball(2))
        ..start();
      run(_wait * 3);
      expect(inPlay(), [1]);

      engine.requeue(1);
      run(_wait * 3);
      expect(inPlay(), isEmpty, reason: 'ball 1 is still leaving');

      engine.ballGone(1);
      run(_wait - _frame);
      expect(inPlay(), isEmpty, reason: 'the random wait');

      engine.step(_frame);
      expect(inPlay(), [2]);
    });

    test('a ball without room stays next until another is gone', () {
      build(
        script: [
          0.5, 0.5, 0, 0, // ball 1, in the middle
          0.5, 0.5, // ball 2, no room there
          0.5, 0.5, 0, 0, // ball 2, once ball 1 is gone
        ],
      );
      engine
        ..add(ball(1))
        ..add(ball(2))
        ..add(ball(3))
        ..start();
      run(_wait * 5);
      expect(inPlay(), [1]);

      engine
        ..requeue(1)
        ..ballGone(1);
      run(_wait);
      expect(inPlay(), [2]);
    });

    test('a ball without room is tried again when it is updated', () {
      build(script: [0.5, 0.5, 0, 0, 0.5, 0.5, 0, 0, 0, 0]);
      engine
        ..add(ball(1))
        ..add(ball(2))
        ..start();
      run(_wait * 3);
      expect(inPlay(), [1]);

      engine
        ..update(ball(2, radius: 10))
        ..step(_frame);
      expect(inPlay(), [1, 2]);
    });
  });

  group('collisions', () {
    test('a ball at its limit leaves and joins the back', () {
      build(maxBalls: 1, script: [0, 0.5, _left, 0]);
      engine
        ..add(ball(1, speed: 100, limit: 2))
        ..add(ball(2))
        ..start();
      run(_wait);
      expect(inPlay(), [1], reason: 'one wall hit so far');

      run(_wait * 3);
      expect(inPlay(), isEmpty);
      expect(leaving, [1]);
      expect(idsOf(engine.leaving), [1]);
      expect(hits, 0, reason: 'walls are silent');

      final center = engine.leaving.single.center;
      run(_wait);
      expect(engine.leaving.single.center, center);

      engine.ballGone(1);
      run(_wait);
      expect(inPlay(), [2]);
    });

    test('the count starts at zero when the ball returns', () {
      build(script: [0, 0.5, _left, 0, 0, 0.5, _left, 0]);
      engine
        ..add(ball(1, speed: 100, limit: 2))
        ..start();
      run(_wait * 4);
      engine.ballGone(1);
      run(_wait * 2);

      expect(inPlay(), [1], reason: 'one wall hit since it returned');
      expect(leaving, [1]);
    });

    test('a ball without a limit never leaves by itself', () {
      build();
      engine
        ..add(ball(1, speed: 1000))
        ..start();
      run(const Duration(seconds: 30));

      expect(inPlay(), [1]);
      expect(leaving, isEmpty);
    });

    test('two balls that hit each other are reported once', () {
      build(script: [0, 0.5, _right, 0, 1, 0.5, _left, 0]);
      engine
        ..add(ball(1, speed: 20))
        ..add(ball(2, speed: 200))
        ..start();
      run(_wait + _frame);
      expect(hits, 0);

      run(_wait * 2);
      expect(hits, 1);
    });

    test('runs without anyone listening to its calls', () {
      build(script: [0, 0.5, _right, 0, 1, 0.5, _left, 0]);
      engine
        ..onBallsHit = null
        ..onBallLeaving = null
        ..onBallTooBig = null
        ..add(ball(1, speed: 20, limit: 1))
        ..add(ball(2, speed: 200))
        ..add(ball(3, radius: 300))
        ..start();
      run(_wait * 3);

      expect(idsOf(engine.leaving), [1]);
    });
  });

  group('the oldest ball', () {
    const limit = Duration(seconds: 5);

    test('leaves when a ball waits and none has left for too long', () {
      build(maxBalls: 2, exitLimit: limit, script: [0, 0, 0, 0, 1, 1, 0, 0]);
      engine
        ..add(ball(1))
        ..add(ball(2))
        ..add(ball(3))
        ..start();
      run(limit - _frame);
      expect(leaving, isEmpty);

      engine.step(_frame);
      expect(leaving, [1]);
      expect(inPlay(), [2]);

      run(limit - _frame);
      expect(leaving, [1], reason: 'the time starts again');
    });

    test('leaves to make room for a ball that found none', () {
      build(exitLimit: limit);
      engine
        ..add(ball(1))
        ..add(ball(2))
        ..start();
      run(limit);

      expect(leaving, [1]);
    });

    test('stays while no ball waits', () {
      build(maxBalls: 1, exitLimit: limit);
      engine
        ..add(ball(1))
        ..start();
      run(limit * 2);

      expect(leaving, isEmpty);
    });

    test('stays when there is room for the waiting ball', () {
      build(exitLimit: limit, script: [0, 0, 0, 0, 1, 1, 0, 0]);
      engine
        ..add(ball(1))
        ..start();
      run(limit * 2);
      engine
        ..add(ball(2))
        ..step(_frame);

      expect(leaving, isEmpty);
      expect(inPlay(), [1, 2]);
    });
  });

  group('start, stop and resume', () {
    test('stop freezes the balls and the waits until resume', () {
      build(script: [0, 0, _right, 0, 1, 1, 0, 0]);
      engine
        ..add(ball(1, speed: 100))
        ..add(ball(2))
        ..start();
      run(_wait);
      final frozen = state(1);

      expect(engine.stop(), isTrue);
      expect(engine.isRunning, isFalse);
      expect(engine.hasStarted, isTrue);
      run(_wait * 10);
      expect(engine.inPlay, [frozen]);

      expect(engine.resume(), isTrue);
      engine.step(_frame);
      expect(state(1).center.dx, closeTo(frozen.center.dx + 1, 1e-6));
      expect(inPlay(), [1, 2]);
    });

    test('stop and resume say when there is nothing to do', () {
      build();
      expect(engine.stop(), isFalse, reason: 'never started');
      expect(engine.resume(), isFalse, reason: 'never started');

      engine.start();
      expect(engine.resume(), isFalse, reason: 'already running');
      engine.stop();
      expect(engine.stop(), isFalse, reason: 'already stopped');
    });

    test('a ball can finish leaving while stopped', () {
      build();
      engine
        ..add(ball(1))
        ..start()
        ..step(_frame)
        ..requeue(1)
        ..stop()
        ..ballGone(1);
      run(_wait * 2);
      expect(engine.leaving, isEmpty);
      expect(inPlay(), isEmpty);

      engine.resume();
      run(_wait);
      expect(inPlay(), [1]);
    });

    test('start empties the arena and queues all in the added order', () {
      build(maxBalls: 2, script: [0, 0, 0, 0, 1, 1, 0, 0]);
      engine
        ..add(ball(1))
        ..add(ball(2))
        ..add(ball(3), first: true)
        ..start();
      run(_wait + _frame);
      expect(inPlay(), [3, 1]);

      engine
        ..requeue(3)
        ..start();
      expect(engine.inPlay, isEmpty);
      expect(engine.leaving, isEmpty);

      engine.step(_frame);
      expect(inPlay(), [1]);
    });

    test('start also resets the counts', () {
      build(script: [0, 0.5, _left, 0, 0, 0.5, _left, 0]);
      engine
        ..add(ball(1, speed: 100, limit: 2))
        ..start();
      run(_wait);
      engine.start();
      run(_wait);

      expect(leaving, isEmpty, reason: 'one wall hit in each run');
    });
  });

  group('requeue', () {
    test('sends a bouncing ball out at once, even when stopped', () {
      build();
      engine
        ..add(ball(1))
        ..start()
        ..step(_frame)
        ..stop();

      expect(engine.requeue(1), isTrue);
      expect(leaving, [1]);
      expect(inPlay(), isEmpty);
    });

    test('refuses a ball that waits, leaves or is not there', () {
      build();
      engine.add(ball(1));
      expect(engine.requeue(1), isFalse);
      expect(engine.requeue(907), isFalse);

      engine
        ..start()
        ..step(_frame)
        ..requeue(1);
      expect(engine.requeue(1), isFalse);
      expect(leaving, [1]);
    });

    test('a ball that is not leaving cannot be gone', () {
      build();
      engine
        ..add(ball(1))
        ..start()
        ..step(_frame)
        ..ballGone(1);

      expect(inPlay(), [1]);
    });
  });

  group('update', () {
    test('changes a bouncing ball in place', () {
      build(script: [0.5, 0.5, _left, 0]);
      engine
        ..add(ball(1, speed: 100))
        ..start()
        ..step(_frame)
        ..update(ball(1, radius: 30, speed: 50));

      expect(state(1).radius, 30);
      expect(state(1).speed, 50);
      expect(state(1).center, const Offset(200, 200));
      expect(state(1).velocity.dx, closeTo(-50, 1e-6));
    });

    test('keeps a ball that grows at a wall inside', () {
      build(script: [0, 0, 0, 0]);
      engine
        ..add(ball(1))
        ..start()
        ..step(_frame)
        ..update(ball(1, radius: 50));

      expect(state(1).center, const Offset(50, 50));
    });

    test('sends a ball that stood still off in a random direction', () {
      build(script: [0.5, 0.5, 0, 0, _right]);
      engine
        ..add(ball(1))
        ..start()
        ..step(_frame)
        ..update(ball(1, speed: 100));

      expect(state(1).velocity, const Offset(100, 0));
    });

    test('keeps the count', () {
      build(script: [0, 0.5, _left, 0]);
      engine
        ..add(ball(1, speed: 100, limit: 5))
        ..start();
      run(_wait);
      engine
        ..update(ball(1, speed: 100, limit: 1))
        ..step(_frame);

      expect(leaving, [1]);
    });

    test('changes a waiting ball for when it comes in', () {
      build();
      engine
        ..add(ball(1))
        ..update(ball(1, radius: 30))
        ..start()
        ..step(_frame);

      expect(state(1).radius, 30);
    });

    test('refuses a ball that is not there', () {
      build();

      expect(() => engine.update(ball(1)), throwsArgumentError);
    });
  });

  group('a ball that is too big', () {
    test('waits, is reported once and lets the others pass', () {
      build();
      engine
        ..add(ball(1, radius: 201))
        ..add(ball(2))
        ..start();
      run(_wait * 2);

      expect(tooBig, [1]);
      expect(inPlay(), [2]);
      expect(leaving, isEmpty);
    });

    test('comes in once it fits', () {
      build();
      engine
        ..add(ball(1, radius: 201))
        ..start()
        ..step(_frame)
        ..update(ball(1, radius: 200))
        ..step(_frame);

      expect(inPlay(), [1]);
      expect(tooBig, [1]);
    });

    test('is reported again after an edit that did not help', () {
      build();
      engine
        ..add(ball(1, radius: 300))
        ..start()
        ..step(_frame)
        ..update(ball(1, radius: 250))
        ..step(_frame);

      expect(tooBig, [1, 1]);
    });

    test('leaves only after a resize has settled', () {
      build();
      engine
        ..add(ball(1, radius: 100))
        ..start()
        ..step(_frame)
        ..resize(const Size(400, 150))
        ..step(_frame);
      expect(inPlay(), [1]);
      expect(tooBig, isEmpty);

      run(const Duration(milliseconds: 250));
      expect(leaving, [1]);
      expect(tooBig, [1]);
    });

    test('is reported again if it fitted in the meantime', () {
      const settle = Duration(milliseconds: 250);
      build(size: const Size(100, 100));
      engine
        ..add(ball(1, radius: 100))
        ..start()
        ..step(_frame)
        ..resize(_size);
      run(settle);
      expect(tooBig, [1]);

      engine.resize(const Size(100, 100));
      run(settle);
      expect(tooBig, [1, 1]);
    });
  });

  group('resize', () {
    test('moves only the balls left outside, just inside the edge', () {
      build(script: [0, 0, 0, 0, 1, 1, 0, 0]);
      engine
        ..add(ball(1))
        ..add(ball(2))
        ..start();
      run(_wait + _frame);
      engine.resize(const Size(300, 400));

      expect(state(1).center, const Offset(20, 20));
      expect(state(2).center, const Offset(280, 380));
    });

    test('also keeps a leaving ball inside', () {
      build(script: [1, 1, 0, 0]);
      engine
        ..add(ball(1))
        ..start()
        ..step(_frame)
        ..requeue(1)
        ..resize(const Size(300, 300));

      expect(engine.leaving.single.center, const Offset(280, 280));
    });

    test('holds everything still until the size has settled', () {
      build(script: [0.5, 0.5, _right, 0]);
      engine
        ..add(ball(1, speed: 100))
        ..start()
        ..step(_frame);
      for (var width = 399.0; width > 380; width--) {
        engine
          ..resize(Size(width, 400))
          ..step(_frame);
      }
      run(const Duration(milliseconds: 230));
      expect(state(1).center, const Offset(200, 200));

      engine.step(_frame);
      expect(state(1).center.dx, closeTo(201, 1e-6));
    });

    test('does not count hits by the moving edge', () {
      build(script: [1, 0.5, _right, 0]);
      engine
        ..add(ball(1, speed: 1, limit: 1))
        ..start()
        ..step(_frame)
        ..resize(const Size(300, 400));
      run(_wait);

      expect(inPlay(), [1]);
    });

    test('the same size again is not a resize', () {
      build(script: [0.5, 0.5, _right, 0]);
      engine
        ..add(ball(1, speed: 100))
        ..start()
        ..step(_frame)
        ..resize(_size)
        ..step(_frame);

      expect(state(1).center.dx, closeTo(201, 1e-6));
    });

    test('does not notify, so it is safe during layout', () {
      build();
      var notified = 0;
      engine
        ..addListener(() => notified++)
        ..resize(const Size(300, 300));

      expect(notified, 0);
    });
  });

  group('calls', () {
    test('come after the step, so they may change the arena', () {
      build(script: [0, 0.5, _left, 0]);
      engine
        ..onBallLeaving = (id) {
          engine
            ..ballGone(id)
            ..add(ball(2))
            ..stop();
        }
        ..add(ball(1, speed: 100, limit: 1))
        ..start();
      run(_wait);

      expect(engine.leaving, isEmpty);
      expect(engine.isRunning, isFalse);
    });

    test('every step notifies', () {
      build();
      var notified = 0;
      engine.start();
      engine
        ..addListener(() => notified++)
        ..step(_frame)
        ..step(_frame);

      expect(notified, 2);
    });
  });

  test('keeps its promises through a long random game', () {
    for (var seed = 0; seed < 5; seed++) {
      final random = Random(seed);
      final maxBalls = 1 + random.nextInt(8);
      final entries = <int, int>{};
      final goneIn = <int, int>{};
      engine = ArenaEngine(
        rules: ArenaRules(maxBalls: maxBalls),
        random: Random(seed),
      )..resize(_size);
      engine.onBallLeaving = (id) => goneIn[id] = 30;
      for (var id = 1; id <= 12; id++) {
        engine.add(ball(id, radius: 10.0 + id, speed: 200, limit: 4));
      }
      engine.start();
      var size = _size;
      var before = <int>{};

      for (var step = 0; step < 20000; step++) {
        if (step % 1000 == 999) {
          size = Size(
            200 + random.nextDouble() * 400,
            200 + random.nextDouble() * 400,
          );
          engine.resize(size);
        }
        engine.step(const Duration(milliseconds: 16));
        goneIn.updateAll((_, steps) => steps - 1);
        for (final id in [...goneIn.keys]) {
          if (goneIn[id]! > 0) continue;
          goneIn.remove(id);
          engine.ballGone(id);
        }

        final now = inPlay().toSet();
        for (final id in now.difference(before)) {
          entries[id] = (entries[id] ?? 0) + 1;
        }
        before = now;
        final onScreen = [...engine.inPlay, ...engine.leaving];
        expect(onScreen.length, lessThanOrEqualTo(maxBalls));
        expect(idsOf(onScreen).toSet().length, onScreen.length);
        for (final BallState(:center, :radius) in onScreen) {
          final inside =
              center.dx >= radius - 1e-6 &&
              center.dy >= radius - 1e-6 &&
              center.dx <= size.width - radius + 1e-6 &&
              center.dy <= size.height - radius + 1e-6;
          expect(inside, isTrue, reason: '$center in $size');
        }
      }
      expect(entries.length, 12, reason: 'every ball gets its turn');
      expect(entries.values.every((count) => count >= 2), isTrue);
      if (seed < 4) engine.dispose();
    }
  });
}

/// Returns the values of a script one by one, then always a half.
class _Script implements Random {
  _Script(List<double> values) : _values = [...values];

  final List<double> _values;

  @override
  double nextDouble() => _values.isEmpty ? 0.5 : _values.removeAt(0);

  @override
  bool nextBool() => throw UnimplementedError();

  @override
  int nextInt(int max) => throw UnimplementedError();
}
