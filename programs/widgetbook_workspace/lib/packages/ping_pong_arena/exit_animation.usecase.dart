// programs/widgetbook_workspace/lib/packages/ping_pong_arena/exit_animation.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:ping_pong_arena/ping_pong_arena.dart'
    show ExitAnimation, ShrinkExit;
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/ping_pong_arena/class_stage.dart'
    show ClassStage, FactCard;
import 'package:widgetbook_workspace/packages/ping_pong_arena/demo_ball.dart'
    show demoBall;

/// [ShrinkExit] at a point in time that a knob sets.
@widgetbook.UseCase(name: 'Progress', type: ShrinkExit)
Widget buildShrinkExitProgress(BuildContext context) =>
    _buildProgress(context, exit: const ShrinkExit());

/// An [ExitAnimation] of one's own: the ball drops out of sight.
@widgetbook.UseCase(name: 'Custom', type: ExitAnimation)
Widget buildExitAnimationCustom(BuildContext context) =>
    _buildProgress(context, exit: const _DropExit());

Widget _buildProgress(BuildContext context, {required ExitAnimation exit}) {
  final progress = context.knobs.double.slider(
    label: 'Progress',
    initialValue: 0.4,
    max: 1,
  );

  return ClassStage(
    children: [
      FactCard(
        title: 'ExitAnimation',
        facts: {
          'duration': exit.duration,
          'progress': progress.toStringAsFixed(2),
        },
      ),
      exit.build(
        context,
        AlwaysStoppedAnimation(progress),
        demoBall(1, radius: 64),
      ),
    ],
  );
}

final class _DropExit implements ExitAnimation {
  const new();

  @override
  Duration get duration => const Duration(milliseconds: 600);

  @override
  Widget build(
    BuildContext context,
    Animation<double> progress,
    Widget child,
  ) => FadeTransition(
    opacity: ReverseAnimation(progress),
    child: SlideTransition(
      position: progress.drive(
        Tween(begin: Offset.zero, end: const Offset(0, 1)),
      ),
      child: child,
    ),
  );
}
