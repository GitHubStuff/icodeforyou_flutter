// programs/widgetbook_workspace/lib/packages/spinners/spin_controller.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:spinners/spinners.dart' show SpinController, SpinWidget;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/spinners/class_stage.dart'
    show ClassStage, FactCard;

/// [SpinController] with a button for every call it has, above what it
/// reports after each of them.
@widgetbook.UseCase(name: 'Interactive', type: SpinController)
Widget buildSpinControllerInteractive(BuildContext context) =>
    const _ControllerDemo();

class _ControllerDemo extends StatefulWidget {
  const new();

  @override
  State<_ControllerDemo> createState() => _ControllerDemoState();
}

class _ControllerDemoState extends State<_ControllerDemo> {
  final SpinController _controller = SpinController(rpm: 20);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _reverse() => _controller.rpm = -_controller.rpm;

  @override
  Widget build(BuildContext context) => ClassStage(
    children: [
      SpinWidget(controller: _controller, child: const FlutterLogo(size: 96)),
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
            onPressed: _controller.stop,
            child: const Text('stop'),
          ),
          FilledButton.tonal(
            onPressed: _controller.resume,
            child: const Text('resume'),
          ),
          OutlinedButton(
            onPressed: _controller.reset,
            child: const Text('reset'),
          ),
          OutlinedButton(onPressed: _reverse, child: const Text('Reverse rpm')),
        ],
      ),
      ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => FactCard(
          title: 'SpinController',
          facts: {
            'rpm': _controller.rpm,
            'isSpinning': _controller.isSpinning,
            'isClockwise': _controller.isClockwise,
            'period': _controller.period,
            'startAngle': _controller.startAngle.toStringAsFixed(1),
            'angle': _controller.angle.toStringAsFixed(1),
          },
        ),
      ),
    ],
  );
}
