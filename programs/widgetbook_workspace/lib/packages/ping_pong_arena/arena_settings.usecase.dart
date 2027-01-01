// programs/widgetbook_workspace/lib/packages/ping_pong_arena/arena_settings.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:ping_pong_arena/ping_pong_arena.dart'
    show
        ArenaFeedback,
        ArenaRules,
        ArenaSound,
        PingPongArena,
        PingPongController;
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/ping_pong_arena/class_stage.dart'
    show ClassStage, FactCard;
import 'package:widgetbook_workspace/packages/ping_pong_arena/demo_ball.dart'
    show demoBall;

const Duration _shortWait = Duration(milliseconds: 50);

/// Two arenas with the same balls and different [ArenaRules].
@widgetbook.UseCase(name: 'Comparison', type: ArenaRules)
Widget buildArenaRulesComparison(BuildContext context) => const ClassStage(
  children: [
    _ArenaDemo(
      title: 'Two slow balls at a time',
      rules: ArenaRules(
        maxBalls: 2,
        speed: 40,
        shortestWait: _shortWait,
        longestWait: _shortWait,
      ),
    ),
    _ArenaDemo(
      title: 'All balls at once, and fast',
      rules: ArenaRules(
        speed: 300,
        shortestWait: _shortWait,
        longestWait: _shortWait,
      ),
    ),
  ],
);

/// An arena whose [ArenaFeedback] is set with knobs.
///
/// Haptics need a device that can vibrate.
@widgetbook.UseCase(name: 'Interactive', type: ArenaFeedback)
Widget buildArenaFeedbackInteractive(BuildContext context) => ClassStage(
  children: [
    _SoundDemo(
      isHapticsOn: context.knobs.boolean(
        label: 'hapticsOn',
        initialValue: true,
      ),
      isCollideSoundOn: context.knobs.boolean(
        label: 'collideSoundOn',
        initialValue: true,
      ),
    ),
  ],
);

/// An [ArenaSound] of one's own, which counts instead of making a noise.
@widgetbook.UseCase(name: 'Custom', type: ArenaSound)
Widget buildArenaSoundCustom(BuildContext context) => const ClassStage(
  children: [_SoundDemo(isHapticsOn: false, isCollideSoundOn: true)],
);

/// [PingPongController] with a button for every call it has, above what it
/// reports.
@widgetbook.UseCase(name: 'Interactive', type: PingPongController)
Widget buildPingPongControllerInteractive(BuildContext context) =>
    const ClassStage(
      children: [
        _ArenaDemo(
          title: 'PingPongController',
          rules: ArenaRules(shortestWait: _shortWait, longestWait: _shortWait),
          hasButtons: true,
        ),
      ],
    );

/// A small arena that starts by itself.
class _ArenaDemo extends StatefulWidget {
  const new({
    required this.title,
    required this.rules,
    this.feedback = const ArenaFeedback(hapticsOn: false),
    this.hasButtons = false,
  });

  final String title;
  final ArenaRules rules;
  final ArenaFeedback feedback;
  final bool hasButtons;

  @override
  State<_ArenaDemo> createState() => _ArenaDemoState();
}

class _ArenaDemoState extends State<_ArenaDemo> {
  static const int _ballCount = 5;

  late final PingPongController _controller;

  int _lastId = 0;

  @override
  void initState() {
    super.initState();
    _controller = PingPongController(rules: widget.rules);
    for (var added = 0; added < _ballCount; added++) {
      _add();
    }
    _controller.start();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add() => _controller.add(demoBall(++_lastId, radius: 18));

  @override
  Widget build(BuildContext context) => Column(
    spacing: 16,
    children: [
      ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => FactCard(
          title: widget.title,
          facts: {
            'isRunning': _controller.isRunning,
            'hasStarted': _controller.hasStarted,
            'isEmpty': _controller.isEmpty,
          },
        ),
      ),
      if (widget.hasButtons)
        _ControllerButtons(controller: _controller, onAdd: _add),
      SizedBox(
        height: 220,
        child: PingPongArena(
          controller: _controller,
          feedback: widget.feedback,
        ),
      ),
    ],
  );
}

class _ControllerButtons extends StatelessWidget {
  const new({required this.controller, required this.onAdd});

  final PingPongController controller;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 8,
    runSpacing: 8,
    children: [
      FilledButton(onPressed: controller.start, child: const Text('start')),
      FilledButton.tonal(onPressed: controller.stop, child: const Text('stop')),
      FilledButton.tonal(
        onPressed: controller.resume,
        child: const Text('resume'),
      ),
      OutlinedButton(onPressed: onAdd, child: const Text('add')),
      OutlinedButton(
        onPressed: () => controller.update(demoBall(1, radius: 36)),
        child: const Text('update ball 1'),
      ),
      OutlinedButton(
        onPressed: () => controller.requeue(1),
        child: const Text('requeue ball 1'),
      ),
    ],
  );
}

/// An arena below the number of collisions it wanted to sound.
class _SoundDemo extends StatefulWidget {
  const new({required this.isHapticsOn, required this.isCollideSoundOn});

  final bool isHapticsOn;
  final bool isCollideSoundOn;

  @override
  State<_SoundDemo> createState() => _SoundDemoState();
}

class _SoundDemoState extends State<_SoundDemo> {
  final _CountingSound _sound = _CountingSound();

  @override
  void dispose() {
    _sound.count.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    spacing: 16,
    children: [
      ValueListenableBuilder<int>(
        valueListenable: _sound.count,
        builder: (context, count, _) => Text('Collide sounds: $count'),
      ),
      _ArenaDemo(
        title: 'ArenaFeedback',
        rules: const ArenaRules(
          shortestWait: _shortWait,
          longestWait: _shortWait,
        ),
        feedback: ArenaFeedback(
          hapticsOn: widget.isHapticsOn,
          collideSound: _sound,
          collideSoundOn: widget.isCollideSoundOn,
        ),
      ),
    ],
  );
}

final class _CountingSound implements ArenaSound {
  final ValueNotifier<int> count = ValueNotifier(0);

  @override
  void play() => count.value++;
}
