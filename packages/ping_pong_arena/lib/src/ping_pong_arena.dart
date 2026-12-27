// packages/ping_pong_arena/lib/src/ping_pong_arena.dart
import 'package:flutter/widgets.dart';
import 'package:ping_pong_arena/src/balls/ball_layer.dart' show BallLayer;
import 'package:ping_pong_arena/src/balls/haptics_switch.dart'
    show HapticsSwitch;
import 'package:ping_pong_arena/src/controllers/ping_pong_controller.dart'
    show PingPongController;
import 'package:ping_pong_arena/src/engine/arena_clock.dart' show ArenaClock;
import 'package:ping_pong_arena/src/exit/exit_animation.dart'
    show ExitAnimation;
import 'package:ping_pong_arena/src/exit/shrink_exit.dart' show ShrinkExit;
import 'package:ping_pong_arena/src/settings/arena_feedback.dart'
    show ArenaFeedback;
import 'package:ping_pong_arena/src/sounds/sound_player.dart' show SoundPlayer;
import 'package:ping_pong_arena/src/toasts/arena_toast.dart' show ArenaToast;

/// An area in which the balls of a [PingPongController] bounce.
///
/// It fills the space it is given, which must be limited in both
/// directions, and draws nothing outside it. It has no background of its
/// own. A controller can serve only one arena at a time.
class PingPongArena extends StatefulWidget {
  /// Creates an arena for the balls of [controller].
  const PingPongArena({
    required this.controller,
    this.feedback = const ArenaFeedback(),
    this.exitAnimation = const ShrinkExit(),
    this.autoStart = true,
    this.onBallTooBig,
    this.emptyMessage = defaultEmptyMessage,
    super.key,
  });

  /// The toast for an arena without balls, unless overridden.
  static const String defaultEmptyMessage = 'No Ping Pong Balls';

  /// Holds the balls, and starts or stops them.
  final PingPongController controller;

  /// The sounds and haptics. Changing them never affects how a ball looks
  /// or moves.
  final ArenaFeedback feedback;

  /// How the balls leave, unless a ball has its own exit.
  ///
  /// Under reduced motion every ball fades out quickly instead.
  final ExitAnimation exitAnimation;

  /// Whether the arena starts a [controller] that was never started.
  final bool autoStart;

  /// Called once with the id of a ball that is too big for the arena.
  ///
  /// The ball waits until it fits, while the others go ahead of it.
  final void Function(int id)? onBallTooBig;

  /// The toast shown when the arena runs without any ball.
  final String emptyMessage;

  @override
  State<PingPongArena> createState() => _PingPongArenaState();
}

class _PingPongArenaState extends State<PingPongArena>
    with SingleTickerProviderStateMixin {
  late final ArenaClock _clock = ArenaClock(this, _step);

  PingPongController get _controller => widget.controller;

  SoundPlayer get _sounds => SoundPlayer(widget.feedback);

  @override
  void initState() {
    super.initState();
    _attach(_controller);
  }

  @override
  void didUpdateWidget(PingPongArena oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == _controller) return;
    _detach(oldWidget.controller);
    _attach(_controller);
  }

  @override
  void dispose() {
    _detach(_controller);
    _clock.dispose();
    super.dispose();
  }

  void _attach(PingPongController controller) {
    controller.addListener(_onControllerChanged);
    controller.engine
      ..onBallsHit = _onBallsHit
      ..onBallLeaving = _onBallLeaving
      ..onBallTooBig = _onBallTooBig;
    _runClock();
    // Not during the build: starting notifies widgets elsewhere.
    WidgetsBinding.instance.addPostFrameCallback((_) => _autoStart());
  }

  /// Leaves the calls alone if another arena has taken them over.
  void _detach(PingPongController controller) {
    controller.removeListener(_onControllerChanged);
    final engine = controller.engine;
    if (engine.onBallsHit != _onBallsHit) return;
    engine
      ..onBallsHit = null
      ..onBallLeaving = null
      ..onBallTooBig = null;
  }

  void _autoStart() {
    if (!mounted || !widget.autoStart || _controller.hasStarted) return;
    _controller.start();
  }

  void _onControllerChanged() => setState(_runClock);

  void _runClock() => _controller.isRunning ? _clock.start() : _clock.stop();

  void _step(Duration elapsed) => _controller.engine.step(elapsed);

  void _onBallsHit() => _sounds.playCollide();

  void _onBallLeaving(int id) =>
      _sounds.playExit(_controller.ballOf(id).exitSound);

  void _onBallTooBig(int id) => widget.onBallTooBig?.call(id);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      _checkBounded(constraints);
      _controller.engine.resize(constraints.biggest);
      return SizedBox.expand(
        child: ClipRect(
          child: HapticsSwitch(
            isOn: widget.feedback.hapticsOn,
            child: Stack(
              fit: StackFit.expand,
              children: [
                BallLayer(
                  controller: _controller,
                  exitAnimation: widget.exitAnimation,
                ),
                if (_controller.isRunning && _controller.isEmpty)
                  ArenaToast(message: widget.emptyMessage),
              ],
            ),
          ),
        ),
      );
    },
  );

  void _checkBounded(BoxConstraints constraints) {
    if (constraints.hasBoundedWidth && constraints.hasBoundedHeight) return;
    throw FlutterError.fromParts([
      ErrorSummary('PingPongArena needs a limited width and height.'),
      ErrorDescription('It was given the constraints $constraints.'),
      ErrorHint(
        'In a Column, Row or scrolling list, wrap it in an Expanded or a '
        'SizedBox.',
      ),
    ]);
  }
}
