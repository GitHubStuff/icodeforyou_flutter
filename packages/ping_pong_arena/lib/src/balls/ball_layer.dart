// packages/ping_pong_arena/lib/src/balls/ball_layer.dart
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';
import 'package:ping_pong_arena/src/balls/ball_state.dart' show BallState;
import 'package:ping_pong_arena/src/controllers/ping_pong_controller.dart'
    show PingPongController;
import 'package:ping_pong_arena/src/engine/arena_engine.dart' show ArenaEngine;
import 'package:ping_pong_arena/src/exit/exit_animation.dart'
    show ExitAnimation;
import 'package:ping_pong_arena/src/exit/fade_exit.dart' show FadeExit;
import 'package:ping_pong_arena/src/exit/leaving_ball.dart' show LeavingBall;

/// Draws every ball on screen where the engine says it is.
///
/// A moving ball is only placed again; its widget is rebuilt when a ball
/// comes, leaves or is updated.
class BallLayer extends StatefulWidget {
  /// Creates the layer for the balls of [controller].
  const BallLayer({
    required this.controller,
    required this.exitAnimation,
    super.key,
  });

  /// Holds the balls and the engine that moves them.
  final PingPongController controller;

  /// The exit of every ball without its own.
  final ExitAnimation exitAnimation;

  @override
  State<BallLayer> createState() => _BallLayerState();
}

class _BallLayerState extends State<BallLayer> {
  /// Keeps the state of a ball's widget when it starts to leave. A ball
  /// that comes back has a new key, so it starts afresh.
  final Map<int, GlobalKey> _keys = {};

  List<int> _inPlay = [];
  List<int> _leaving = [];

  ArenaEngine get _engine => widget.controller.engine;

  @override
  void initState() {
    super.initState();
    _listenTo(widget.controller);
    _readBalls();
  }

  @override
  void didUpdateWidget(BallLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    _stopListeningTo(oldWidget.controller);
    _listenTo(widget.controller);
    _keys.clear();
    _readBalls();
  }

  @override
  void dispose() {
    _stopListeningTo(widget.controller);
    super.dispose();
  }

  void _listenTo(PingPongController controller) {
    controller.addListener(_onBallsChanged);
    controller.engine.addListener(_onStep);
  }

  void _stopListeningTo(PingPongController controller) {
    controller.removeListener(_onBallsChanged);
    controller.engine.removeListener(_onStep);
  }

  void _onBallsChanged() => setState(() {});

  void _onStep() {
    if (_readBalls()) setState(() {});
  }

  /// Returns whether a ball has come, started to leave or gone.
  bool _readBalls() {
    final inPlay = _idsOf(_engine.inPlay);
    final leaving = _idsOf(_engine.leaving);
    if (listEquals(inPlay, _inPlay) && listEquals(leaving, _leaving)) {
      return false;
    }
    _inPlay = inPlay;
    _leaving = leaving;
    final onScreen = {...inPlay, ...leaving};
    _keys.removeWhere((id, _) => !onScreen.contains(id));
    for (final id in onScreen) {
      _keys.putIfAbsent(id, GlobalKey.new);
    }
    return true;
  }

  List<int> _idsOf(Iterable<BallState> balls) => [
    for (final ball in balls) ball.id,
  ];

  @override
  Widget build(BuildContext context) => CustomMultiChildLayout(
    delegate: _BallPlacement(_engine),
    children: [
      for (final id in _leaving) _place(id, _buildLeaving(id)),
      for (final id in _inPlay) _place(id, _buildBall(id)),
    ],
  );

  Widget _place(int id, Widget ball) => LayoutId(
    key: ValueKey(id),
    id: id,
    child: RepaintBoundary(child: ball),
  );

  Widget _buildBall(int id) =>
      KeyedSubtree(key: _keys[id], child: widget.controller.ballOf(id));

  Widget _buildLeaving(int id) => LeavingBall(
    exit: _exitOf(id),
    onGone: () => _engine.ballGone(id),
    child: _buildBall(id),
  );

  /// The quick fade under reduced motion, else the ball's own exit, else
  /// the arena's.
  ExitAnimation _exitOf(int id) {
    final reducedMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reducedMotion) return const FadeExit();
    return widget.controller.ballOf(id).exitAnimation ?? widget.exitAnimation;
  }
}

/// Places the balls again after every step, without rebuilding them.
class _BallPlacement extends MultiChildLayoutDelegate {
  _BallPlacement(this._engine) : super(relayout: _engine);

  final ArenaEngine _engine;

  @override
  void performLayout(Size size) {
    _engine.inPlay.forEach(_place);
    _engine.leaving.forEach(_place);
  }

  void _place(BallState ball) {
    final BallState(:id, :radius, :center) = ball;
    layoutChild(id, BoxConstraints.tight(Size.fromRadius(radius)));
    positionChild(id, center - Offset(radius, radius));
  }

  @override
  bool shouldRelayout(_BallPlacement oldDelegate) => true;
}
