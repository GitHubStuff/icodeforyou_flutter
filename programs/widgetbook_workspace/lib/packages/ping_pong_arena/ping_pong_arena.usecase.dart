// programs/widgetbook_workspace/lib/packages/ping_pong_arena/ping_pong_arena.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:ping_pong_arena/ping_pong_arena.dart'
    show
        ArenaFeedback,
        ArenaRules,
        ArenaSound,
        ExitAnimation,
        PingPongArena,
        PingPongBall,
        PingPongController,
        ShrinkExit;
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/ping_pong_arena/demo_ball.dart'
    show demoBall;

/// Waits short enough that a use case fills up at once.
const Duration _shortestWait = Duration(milliseconds: 50);
const Duration _longestWait = Duration(milliseconds: 250);

/// Collisions after which a ball leaves, where the use case is about leaving.
const int _fewCollisions = 4;

/// [PingPongArena] with knobs for its rules and its balls.
@widgetbook.UseCase(name: 'Interactive', type: PingPongArena)
Widget buildPingPongArenaInteractive(BuildContext context) {
  final ballCount = context.knobs.int.slider(
    label: 'Balls',
    initialValue: 8,
    min: 1,
    max: 40,
  );
  final maxBalls = context.knobs.intOrNull.slider(
    label: 'Most balls at once',
    initialValue: 6,
    min: 1,
    max: 40,
  );
  final speed = context.knobs.double.slider(
    label: 'Speed (pixels per second)',
    initialValue: ArenaRules.defaultSpeed,
    min: 0,
    max: 600,
  );
  final collisionLimit = context.knobs.intOrNull.slider(
    label: 'Collisions before a ball leaves',
    initialValue: 10,
    min: 1,
    max: 50,
  );

  return _ArenaDemo(
    // The rules are fixed for the life of a controller.
    key: ValueKey((ballCount, maxBalls, speed, collisionLimit)),
    rules: _rules(maxBalls: maxBalls, speed: speed),
    balls: [
      for (var id = 1; id <= ballCount; id++)
        demoBall(id, collisionLimit: collisionLimit),
    ],
  );
}

/// Balls that leave with the exit chosen by a knob.
@widgetbook.UseCase(name: 'Exit Animation', type: PingPongArena)
Widget buildPingPongArenaExitAnimation(BuildContext context) {
  const exits = <String, ExitAnimation>{
    'ShrinkExit': ShrinkExit(),
    'Slow ShrinkExit': ShrinkExit(duration: Duration(seconds: 2)),
    'Custom: spin and fade': _SpinExit(),
  };
  final exit = context.knobs.object.dropdown<String>(
    label: 'Exit',
    options: exits.keys.toList(),
    initialOption: exits.keys.last,
  );

  return _ArenaDemo(
    rules: _rules(maxBalls: 4),
    exitAnimation: exits[exit]!,
    balls: [
      for (var id = 1; id <= 8; id++)
        demoBall(id, collisionLimit: _fewCollisions),
    ],
  );
}

/// The moments at which an arena plays a sound, counted instead of heard.
@widgetbook.UseCase(name: 'Sounds', type: PingPongArena)
Widget buildPingPongArenaSounds(BuildContext context) => _SoundDemo(
  isCollideSoundOn: context.knobs.boolean(
    label: 'Collide sound on',
    initialValue: true,
  ),
  isExitSoundOn: context.knobs.boolean(
    label: 'Exit sound on',
    initialValue: true,
  ),
);

/// Buttons that change a ball or send it away while it bounces.
@widgetbook.UseCase(name: 'Update and Requeue', type: PingPongArena)
Widget buildPingPongArenaUpdateAndRequeue(BuildContext context) => _ArenaDemo(
  rules: _rules(),
  balls: [for (var id = 1; id <= 4; id++) demoBall(id)],
  actions: {
    'Grow ball 1': (controller) => controller.update(demoBall(1, radius: 48)),
    'Shrink ball 1': (controller) => controller.update(demoBall(1, radius: 16)),
    'Requeue ball 2': (controller) => controller.requeue(2),
  },
);

/// An arena without balls, which says so after a second.
@widgetbook.UseCase(name: 'Empty', type: PingPongArena)
Widget buildPingPongArenaEmpty(BuildContext context) => _ArenaDemo(
  rules: _rules(),
  emptyMessage: context.knobs.string(
    label: 'Empty message',
    initialValue: PingPongArena.defaultEmptyMessage,
  ),
);

/// A ball too big for the arena, which waits while the others go ahead.
@widgetbook.UseCase(name: 'Ball Too Big', type: PingPongArena)
Widget buildPingPongArenaBallTooBig(BuildContext context) => _ArenaDemo(
  rules: _rules(),
  balls: [demoBall(1, radius: 5000), demoBall(2), demoBall(3)],
);

ArenaRules _rules({int? maxBalls, double speed = ArenaRules.defaultSpeed}) =>
    ArenaRules(
      maxBalls: maxBalls,
      speed: speed,
      shortestWait: _shortestWait,
      longestWait: _longestWait,
    );

/// Owns the controller of an arena, and the buttons that start and stop it.
class _ArenaDemo extends StatefulWidget {
  const new({
    required this.rules,
    this.balls = const [],
    this.actions = const {},
    this.exitAnimation = const ShrinkExit(),
    this.feedback = const ArenaFeedback(),
    this.emptyMessage = PingPongArena.defaultEmptyMessage,
    super.key,
  });

  final ArenaRules rules;
  final List<PingPongBall> balls;

  /// Extra buttons: what each one does, by its label.
  final Map<String, ValueChanged<PingPongController>> actions;

  final ExitAnimation exitAnimation;
  final ArenaFeedback feedback;
  final String emptyMessage;

  @override
  State<_ArenaDemo> createState() => _ArenaDemoState();
}

class _ArenaDemoState extends State<_ArenaDemo> {
  late final PingPongController _controller;

  int? _tooBigId;

  @override
  void initState() {
    super.initState();
    _controller = PingPongController(rules: widget.rules);
    widget.balls.forEach(_controller.add);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showTooBig(int id) {
    if (mounted) setState(() => _tooBigId = id);
  }

  @override
  Widget build(BuildContext context) => Material(
    child: Column(
      children: [
        _ArenaButtons(controller: _controller, actions: widget.actions),
        if (_tooBigId case final id?) Text('onBallTooBig: ball $id'),
        Expanded(
          child: PingPongArena(
            controller: _controller,
            feedback: widget.feedback,
            exitAnimation: widget.exitAnimation,
            emptyMessage: widget.emptyMessage,
            onBallTooBig: _showTooBig,
          ),
        ),
      ],
    ),
  );
}

/// Start, stop and resume, followed by the use case's own [actions].
class _ArenaButtons extends StatelessWidget {
  const new({required this.controller, required this.actions});

  final PingPongController controller;
  final Map<String, ValueChanged<PingPongController>> actions;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => Padding(
      padding: const EdgeInsets.all(8),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          FilledButton(
            onPressed: controller.start,
            child: const Text('Start over'),
          ),
          FilledButton.tonal(
            onPressed: controller.isRunning
                ? controller.stop
                : controller.resume,
            child: Text(controller.isRunning ? 'Stop' : 'Resume'),
          ),
          for (final MapEntry(key: label, value: action) in actions.entries)
            OutlinedButton(
              onPressed: () => action(controller),
              child: Text(label),
            ),
        ],
      ),
    ),
  );
}

/// An arena above the number of sounds it has asked for.
class _SoundDemo extends StatefulWidget {
  const new({required this.isCollideSoundOn, required this.isExitSoundOn});

  final bool isCollideSoundOn;
  final bool isExitSoundOn;

  @override
  State<_SoundDemo> createState() => _SoundDemoState();
}

class _SoundDemoState extends State<_SoundDemo> {
  final _CountingSound _collideSound = _CountingSound();
  final _CountingSound _exitSound = _CountingSound();

  @override
  void dispose() {
    _collideSound.count.dispose();
    _exitSound.count.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Material(
    child: Column(
      children: [
        Expanded(
          child: _ArenaDemo(
            rules: _rules(),
            feedback: ArenaFeedback(
              collideSound: _collideSound,
              collideSoundOn: widget.isCollideSoundOn,
              exitSoundOn: widget.isExitSoundOn,
            ),
            balls: [
              for (var id = 1; id <= 10; id++)
                demoBall(
                  id,
                  collisionLimit: _fewCollisions,
                  exitSound: _exitSound,
                ),
            ],
          ),
        ),
        _SoundCount(label: 'Collide', sound: _collideSound),
        _SoundCount(label: 'Exit', sound: _exitSound),
      ],
    ),
  );
}

/// How often [sound] was played.
class _SoundCount extends StatelessWidget {
  const new({required this.label, required this.sound});

  final String label;
  final _CountingSound sound;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: sound.count,
    builder: (context, count, _) => Padding(
      padding: const EdgeInsets.all(8),
      child: Text('$label sounds: $count'),
    ),
  );
}

/// Counts how often it is played, so that use cases stay silent.
final class _CountingSound implements ArenaSound {
  final ValueNotifier<int> count = ValueNotifier(0);

  @override
  void play() => count.value++;
}

/// Turns the ball once while it fades out.
final class _SpinExit implements ExitAnimation {
  const new();

  @override
  Duration get duration => const Duration(milliseconds: 800);

  @override
  Widget build(
    BuildContext context,
    Animation<double> progress,
    Widget child,
  ) => FadeTransition(
    opacity: ReverseAnimation(progress),
    child: RotationTransition(turns: progress, child: child),
  );
}
