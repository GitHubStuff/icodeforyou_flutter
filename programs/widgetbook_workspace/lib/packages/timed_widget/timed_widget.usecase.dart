// programs/widgetbook_workspace/lib/packages/timed_widget/timed_widget.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:timed_widget/timed_widget.dart' show TimedWidget;
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// [TimedWidget] that makes way for a button when its time is up.
@widgetbook.UseCase(name: 'Interactive', type: TimedWidget)
Widget buildTimedWidgetInteractive(BuildContext context) {
  final milliseconds = context.knobs.int.slider(
    label: 'Duration (ms)',
    description: 'A change restarts the timer while it is running.',
    initialValue: 1250,
    min: 250,
    max: 10000,
  );

  return Material(
    child: Center(
      child: _TimedDemo(duration: Duration(milliseconds: milliseconds)),
    ),
  );
}

/// Shows a [TimedWidget] until it finishes, then offers to run it again.
class _TimedDemo extends StatefulWidget {
  const new({required this.duration});

  final Duration duration;

  @override
  State<_TimedDemo> createState() => _TimedDemoState();
}

class _TimedDemoState extends State<_TimedDemo> {
  bool _isFinished = false;

  @override
  Widget build(BuildContext context) => _isFinished
      ? FilledButton(
          onPressed: () => setState(() => _isFinished = false),
          child: const Text('onFinish was called. Run again'),
        )
      : TimedWidget(
          duration: widget.duration,
          onFinish: () => setState(() => _isFinished = true),
          child: Text('Shown for ${widget.duration.inMilliseconds} ms'),
        );
}
