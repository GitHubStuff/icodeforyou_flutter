// packages/ping_pong_arena/lib/src/engine/arena_engine.dart
import 'dart:math' show Random;
import 'dart:ui' show Size, VoidCallback;

import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:ping_pong_arena/src/balls/ball_queue.dart' show BallQueue;
import 'package:ping_pong_arena/src/balls/ball_spec.dart' show BallSpec;
import 'package:ping_pong_arena/src/balls/ball_state.dart' show BallState;
import 'package:ping_pong_arena/src/collisions/collision_counter.dart'
    show CollisionCounter;
import 'package:ping_pong_arena/src/engine/bounce_step.dart' show BounceStep;
import 'package:ping_pong_arena/src/engine/resize_pause.dart' show ResizePause;
import 'package:ping_pong_arena/src/entry/entry_spot.dart' show EntrySpot;
import 'package:ping_pong_arena/src/entry/entry_timer.dart' show EntryTimer;
import 'package:ping_pong_arena/src/entry/entry_velocity.dart'
    show EntryVelocity;
import 'package:ping_pong_arena/src/entry/entry_wait.dart' show EntryWait;
import 'package:ping_pong_arena/src/exit/exit_timer.dart' show ExitTimer;
import 'package:ping_pong_arena/src/physics/ping_physics.dart' show PingPhysics;
import 'package:ping_pong_arena/src/settings/arena_rules.dart' show ArenaRules;

enum _Phase { idle, running, stopped }

/// Runs the arena: who comes in, who bounces and who leaves.
///
/// It only coordinates; each rule lives in a class of its own. It owns no
/// clock and draws nothing. The arena widget gives it the size and the
/// time that passes, and is notified after every step.
class ArenaEngine extends ChangeNotifier {
  /// Creates an engine without balls that waits for [start].
  ///
  /// Pass a [random] to make the entries predictable in tests.
  ArenaEngine({ArenaRules rules = const ArenaRules(), Random? random})
    : _maxBalls = rules.maxBalls,
      _entryTimer = EntryTimer(
        EntryWait(
          shortest: rules.shortestWait,
          longest: rules.longestWait,
          random: random,
        ),
      ),
      _entrySpot = EntrySpot(tries: rules.spotTries, random: random),
      _entryVelocity = EntryVelocity(random: random),
      _exitTimer = ExitTimer(limit: rules.exitLimit);

  /// Called for each pair of balls that begins to touch.
  VoidCallback? onBallsHit;

  /// Called when a ball starts to leave. Answer with [ballGone].
  void Function(int id)? onBallLeaving;

  /// Called once when a ball turns out too big for the arena.
  ///
  /// The ball waits until it fits. It is called again only if the ball is
  /// updated, or has fitted in the meantime.
  void Function(int id)? onBallTooBig;

  static const PingPhysics _physics = PingPhysics();

  final int? _maxBalls;
  final EntryTimer _entryTimer;
  final EntrySpot _entrySpot;
  final EntryVelocity _entryVelocity;
  final ExitTimer _exitTimer;
  final ResizePause _resizePause = ResizePause();
  final CollisionCounter _counter = CollisionCounter();
  late final BounceStep _bounceStep = BounceStep(_counter);

  final BallQueue _queue = BallQueue();

  /// Every ball, on screen or not, in the order it was added.
  final Map<int, BallSpec> _specs = {};

  /// The bouncing balls, the one that came in first at the front.
  final Map<int, BallState> _inPlay = {};
  final Map<int, BallState> _leaving = {};
  final Set<int> _reportedTooBig = {};

  /// Calls to the arena, held back until the step is complete.
  final List<VoidCallback> _events = [];

  _Phase _phase = _Phase.idle;
  Size? _bounds;
  bool _checkSizes = false;

  /// The next ball, if no place was found for it. It is not tried again
  /// until there may be room.
  int? _withoutRoom;

  /// Whether the balls are bouncing, so that [step] has work to do.
  bool get isRunning => _phase == _Phase.running;

  /// Whether [start] was ever called.
  bool get hasStarted => _phase != _Phase.idle;

  /// The bouncing balls, the one on screen longest first.
  Iterable<BallState> get inPlay => _inPlay.values;

  /// The balls that are leaving, each where it stopped bouncing.
  Iterable<BallState> get leaving => _leaving.values;

  /// Adds a ball to the back of the queue, or to the front if [first].
  ///
  /// Throws an [ArgumentError] if its id is already there.
  void add(BallSpec ball, {bool first = false}) {
    if (_specs.containsKey(ball.id)) {
      throw ArgumentError.value(ball.id, 'ball.id', 'is already in the arena');
    }
    _specs[ball.id] = ball;
    _queue.add(ball.id, first: first);
    _checkSizes = true;
  }

  /// Replaces the ball with the same id.
  ///
  /// A bouncing ball changes at once, and keeps its place, direction and
  /// count. Throws an [ArgumentError] if there is no such ball.
  void update(BallSpec ball) {
    if (!_specs.containsKey(ball.id)) {
      throw ArgumentError.value(ball.id, 'ball.id', 'is not in the arena');
    }
    _specs[ball.id] = ball;
    _reportedTooBig.remove(ball.id);
    _checkSizes = true;
    if (_withoutRoom == ball.id) _withoutRoom = null;

    final state = _inPlay[ball.id];
    if (state == null) return;
    _inPlay[ball.id] = _keepInside(_resized(state, ball));
    notifyListeners();
  }

  /// Makes a bouncing ball leave now and join the back of the queue.
  ///
  /// Returns `false` if the ball is not bouncing.
  bool requeue(int id) {
    if (!_inPlay.containsKey(id)) return false;
    _leave(id);
    _announce();
    return true;
  }

  /// Begins with an empty arena and every ball in the queue.
  ///
  /// The first start keeps the order of the queue. A later one goes back
  /// to the order in which the balls were added.
  void start() {
    if (hasStarted) _requeueAll();
    _phase = _Phase.running;
    _entryTimer.clear();
    _exitTimer.reset();
    _withoutRoom = null;
    notifyListeners();
  }

  /// Freezes the arena until [resume] or [start].
  ///
  /// A ball that is leaving still finishes. Returns `false` if the arena
  /// was not running.
  bool stop() => _change(from: _Phase.running, to: _Phase.stopped);

  /// Carries on after [stop]. Returns `false` if the arena was not stopped.
  bool resume() => _change(from: _Phase.stopped, to: _Phase.running);

  /// Gives the arena a new size and keeps every ball inside it.
  ///
  /// Hits by a moving edge are not counted, and the balls hold still until
  /// the size has settled. Does not notify, so it is safe during layout.
  void resize(Size size) {
    if (size.isEmpty || size == _bounds) return;
    if (_bounds != null) _resizePause.restart();
    _bounds = size;
    _checkSizes = true;
    _withoutRoom = null;
    _inPlay.updateAll((_, ball) => _keepInside(ball));
    _leaving.updateAll((_, ball) => _keepInside(ball));
  }

  /// Advances the arena by [elapsed], the time since the last step.
  ///
  /// Does nothing unless the arena is running and has a size.
  void step(Duration elapsed) {
    final bounds = _bounds;
    if (!isRunning || bounds == null) return;
    _resizePause.advance(elapsed);
    if (_resizePause.isActive) return;

    _entryTimer.advance(elapsed);
    _exitTimer.advance(elapsed);
    if (_checkSizes) _handleTooBig();
    _bounce(bounds, elapsed);
    _sendOutAtLimit();
    _letNextIn(bounds);
    _sendOutOldest();
    _announce();
  }

  /// Tells the engine that a leaving ball is gone, so its place is free.
  void ballGone(int id) {
    if (_leaving.remove(id) == null) return;
    _withoutRoom = null;
    if (_entryTimer.isUp) _entryTimer.restart();
    notifyListeners();
  }

  bool get _isFull {
    final max = _maxBalls;
    return max != null && _inPlay.length + _leaving.length >= max;
  }

  /// The first waiting ball that is off the screen and fits the arena.
  int? get _next => _queue.ids
      .where((id) => !_leaving.containsKey(id) && _fits(id))
      .firstOrNull;

  bool _fits(int id) => _specs[id]!.radius * 2 <= _bounds!.shortestSide;

  bool _change({required _Phase from, required _Phase to}) {
    if (_phase != from) return false;
    _phase = to;
    notifyListeners();
    return true;
  }

  void _handleTooBig() {
    _checkSizes = false;
    for (final id in _specs.keys) {
      if (_fits(id)) {
        _reportedTooBig.remove(id);
        continue;
      }
      if (_inPlay.containsKey(id)) _leave(id);
      if (_reportedTooBig.add(id)) _events.add(() => onBallTooBig?.call(id));
    }
  }

  void _bounce(Size bounds, Duration elapsed) {
    final newContacts = _bounceStep.run(_inPlay, bounds, elapsed);
    for (var i = 0; i < newContacts; i++) {
      _events.add(() => onBallsHit?.call());
    }
  }

  void _sendOutAtLimit() {
    bool isAtLimit(int id) {
      final limit = _specs[id]!.collisionLimit;
      return limit != null && _counter.countOf(id) >= limit;
    }

    _inPlay.keys.where(isAtLimit).toList().forEach(_leave);
  }

  void _letNextIn(Size bounds) {
    if (!_entryTimer.isUp || _isFull) return;
    final id = _next;
    if (id == null || id == _withoutRoom) return;

    final BallSpec(:radius, :speed) = _specs[id]!;
    final center = _entrySpot.find(
      radius: radius,
      bounds: bounds,
      others: _inPlay.values.followedBy(_leaving.values),
    );
    if (center == null) {
      _withoutRoom = id;
      return;
    }
    _queue.remove(id);
    _inPlay[id] = BallState(
      id: id,
      radius: radius,
      speed: speed,
      center: center,
      velocity: _entryVelocity.next(speed: speed),
    );
    _entryTimer.restart();
  }

  /// Makes room after too long without a ball leaving, if one needs it.
  void _sendOutOldest() {
    if (!_exitTimer.isUp || _inPlay.isEmpty) return;
    final id = _next;
    if (id == null) return;
    if (_isFull || id == _withoutRoom) _leave(_inPlay.keys.first);
  }

  void _requeueAll() {
    _inPlay.keys.forEach(_counter.reset);
    _inPlay.clear();
    _leaving.clear();
    _queue.clear();
    _specs.keys.forEach(_queue.add);
  }

  void _leave(int id) {
    _leaving[id] = _inPlay.remove(id)!;
    _counter.reset(id);
    _exitTimer.reset();
    _queue.add(id);
    _events.add(() => onBallLeaving?.call(id));
  }

  BallState _resized(BallState state, BallSpec ball) {
    final pace = state.velocity.distance;
    return BallState(
      id: ball.id,
      radius: ball.radius,
      speed: ball.speed,
      center: state.center,
      velocity: pace == 0
          ? _entryVelocity.next(speed: ball.speed)
          : state.velocity / pace * ball.speed,
    );
  }

  BallState _keepInside(BallState ball) =>
      _physics.reflectOffWalls(ball, _bounds!).ball;

  /// Notifies, then makes the calls that were held back.
  void _announce() {
    notifyListeners();
    final events = List.of(_events);
    _events.clear();
    for (final event in events) {
      event();
    }
  }
}
