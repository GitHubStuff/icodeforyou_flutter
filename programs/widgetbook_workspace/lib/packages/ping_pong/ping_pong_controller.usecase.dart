// programs/widgetbook_workspace/lib/packages/ping_pong/ping_pong_controller.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:ping_pong/ping_pong.dart'
    show BallTooLargeError, PingPong, PingPongBall, PingPongController;
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/ping_pong/class_stage.dart'
    show ClassStage, FactCard;

const int _ballCount = 5;

/// [PingPongController] with a button for every call it has, above what it
/// reports.
@widgetbook.UseCase(name: 'Interactive', type: PingPongController)
Widget buildPingPongControllerInteractive(BuildContext context) =>
    const _ControllerDemo();

/// The error for a ball that does not fit in its arena.
@widgetbook.UseCase(name: 'Message', type: BallTooLargeError)
Widget buildBallTooLargeErrorMessage(BuildContext context) {
  final error = BallTooLargeError(
    index: context.knobs.int.slider(label: 'index', initialValue: 2, max: 10),
    radius: context.knobs.double.slider(
      label: 'radius',
      initialValue: 250,
      min: 1,
      max: 1000,
    ),
    bounds: const Size(400, 300),
  );

  return ClassStage(
    children: [
      FactCard(
        title: 'BallTooLargeError',
        facts: {
          'index': error.index,
          'radius': error.radius,
          'bounds': error.bounds,
          'toString()': error,
        },
      ),
    ],
  );
}

class _ControllerDemo extends StatefulWidget {
  const new();

  @override
  State<_ControllerDemo> createState() => _ControllerDemoState();
}

class _ControllerDemoState extends State<_ControllerDemo> {
  final PingPongController _controller = PingPongController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClassStage(
    children: [
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          FilledButton(
            onPressed: _controller.start,
            child: const Text('start'),
          ),
          FilledButton.tonal(
            onPressed: _controller.pause,
            child: const Text('pause'),
          ),
          OutlinedButton(
            onPressed: _controller.reset,
            child: const Text('reset'),
          ),
        ],
      ),
      ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => FactCard(
          title: 'PingPongController',
          facts: {
            'isRunning': _controller.isRunning,
            'displayedCount': _controller.displayedCount,
            'queuedCount': _controller.queuedCount,
            'allSpawned': _controller.allSpawned,
          },
        ),
      ),
      SizedBox(
        height: 300,
        child: PingPong(
          controller: _controller,
          pingpongBall: [
            for (var number = 1; number <= _ballCount; number++)
              PingPongBall(
                radius: 20,
                border: Theme.of(context).colorScheme.outline,
                child: Center(child: Text('$number')),
              ),
          ],
        ),
      ),
    ],
  );
}
