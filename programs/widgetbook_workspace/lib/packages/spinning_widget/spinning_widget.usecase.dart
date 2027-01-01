// programs/widgetbook_workspace/lib/packages/spinning_widget/spinning_widget.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:spinning_widget/spinning_widget.dart' show SpinningWidget;
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const double _logoSize = 120;

/// [SpinningWidget] with knobs for its duration and number of spins.
@widgetbook.UseCase(name: 'Interactive', type: SpinningWidget)
Widget buildSpinningWidgetInteractive(BuildContext context) {
  final milliseconds = context.knobs.int.slider(
    label: 'Duration (ms)',
    initialValue: 2000,
    min: 250,
    max: 10000,
  );
  final spinCount = context.knobs.double.slider(
    label: 'Spin count',
    initialValue: 6,
    min: -12,
    max: 12,
    divisions: 48,
  );

  return _ReplayDemo(
    duration: Duration(milliseconds: milliseconds),
    spinCount: spinCount,
  );
}

/// [SpinningWidget] on a device that asks for reduced motion.
///
/// The child stands still, and the end is still reported on time.
@widgetbook.UseCase(name: 'Reduced Motion', type: SpinningWidget)
Widget buildSpinningWidgetReducedMotion(BuildContext context) => MediaQuery(
  data: MediaQuery.of(context).copyWith(disableAnimations: true),
  child: const _ReplayDemo(duration: Duration(seconds: 2), spinCount: 6),
);

/// Plays a [SpinningWidget] again on request and reports when it ends.
class _ReplayDemo extends StatefulWidget {
  const new({required this.duration, required this.spinCount});

  final Duration duration;
  final double spinCount;

  @override
  State<_ReplayDemo> createState() => _ReplayDemoState();
}

class _ReplayDemoState extends State<_ReplayDemo> {
  int _plays = 1;
  int _completions = 0;

  @override
  Widget build(BuildContext context) => Material(
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 48,
        children: [
          SpinningWidget(
            // A new number of spins only shows when the animation restarts.
            key: ValueKey((_plays, widget.spinCount)),
            duration: widget.duration,
            spinCount: widget.spinCount,
            onCompleted: () => setState(() => _completions++),
            child: const FlutterLogo(size: _logoSize),
          ),
          Text('onCompleted: $_completions'),
          FilledButton(
            onPressed: () => setState(() => _plays++),
            child: const Text('Replay'),
          ),
        ],
      ),
    ),
  );
}
