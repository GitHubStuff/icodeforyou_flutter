// packages/ping_pong_arena/lib/src/controllers/ping_pong_controller.dart
import 'package:flutter/foundation.dart' show ChangeNotifier, internal;
import 'package:ping_pong_arena/src/balls/ball_spec.dart' show BallSpec;
import 'package:ping_pong_arena/src/balls/ping_pong_ball.dart'
    show PingPongBall;
import 'package:ping_pong_arena/src/engine/arena_engine.dart' show ArenaEngine;
import 'package:ping_pong_arena/src/settings/arena_rules.dart' show ArenaRules;

/// Lets the app put balls in an arena and start or stop it.
///
/// Create it in the screen's state, give it to the arena and to whatever
/// adds balls, and [dispose] it with the screen. It notifies when the
/// balls or [isRunning] change, not when the balls move.
class PingPongController extends ChangeNotifier {
  /// Creates a controller without balls, for an arena with these [rules].
  PingPongController({ArenaRules rules = const ArenaRules()})
    : _arenaSpeed = rules.speed,
      engine = ArenaEngine(rules: rules);

  /// Runs the arena. Only for the arena widget.
  @internal
  final ArenaEngine engine;

  final double _arenaSpeed;

  final Map<int, PingPongBall> _balls = {};

  /// Whether the balls are bouncing.
  bool get isRunning => engine.isRunning;

  /// Whether [start] was ever called.
  bool get hasStarted => engine.hasStarted;

  /// Whether no ball was ever added.
  bool get isEmpty => _balls.isEmpty;

  /// Adds [ball] to the back of the queue, or to the front if [first].
  ///
  /// It comes in when its turn comes; the other balls keep bouncing.
  /// Throws an [ArgumentError] if a ball with the same id is there already.
  void add(PingPongBall ball, {bool first = false}) {
    engine.add(_specOf(ball), first: first);
    _keep(ball);
  }

  /// Replaces the ball that has the same id, for example after an edit.
  ///
  /// If it is bouncing, it changes at once and keeps its place, direction
  /// and count. Throws an [ArgumentError] if there is no such ball.
  void update(PingPongBall ball) {
    engine.update(_specOf(ball));
    _keep(ball);
  }

  /// Makes a bouncing ball leave now and join the back of the queue.
  ///
  /// Returns `false` if that ball is not bouncing.
  bool requeue(int id) => engine.requeue(id);

  /// Begins with an empty arena and every ball in the queue.
  void start() {
    engine.start();
    notifyListeners();
  }

  /// Freezes the arena until [resume] or [start].
  ///
  /// A ball that is leaving still finishes. Returns `false` if there was
  /// nothing to stop, so that the app can say so.
  bool stop() => _notifyIf(changed: engine.stop());

  /// Carries on after [stop]. Returns `false` if it was not stopped.
  bool resume() => _notifyIf(changed: engine.resume());

  /// The ball with this [id], as last added or updated. Only for the
  /// arena widget.
  @internal
  PingPongBall ballOf(int id) => _balls[id]!;

  @override
  void dispose() {
    engine.dispose();
    super.dispose();
  }

  BallSpec _specOf(PingPongBall ball) => BallSpec(
    id: ball.id,
    radius: ball.radius,
    speed: ball.speed ?? _arenaSpeed,
    collisionLimit: ball.collisionLimit,
  );

  void _keep(PingPongBall ball) {
    _balls[ball.id] = ball;
    notifyListeners();
  }

  bool _notifyIf({required bool changed}) {
    if (changed) notifyListeners();
    return changed;
  }
}
