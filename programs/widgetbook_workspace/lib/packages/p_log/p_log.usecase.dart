// programs/widgetbook_workspace/lib/packages/p_log/p_log.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:p_log/p_log.dart' show PLog;
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// Each [PLog] level with knobs for the message and its tag.
@widgetbook.UseCase(name: 'Interactive', type: PLog)
Widget buildPLogInteractive(BuildContext context) {
  final message = context.knobs.string(
    label: 'Message',
    initialValue: 'Hello from Widgetbook',
  );
  final tag = context.knobs.string(
    label: 'Tag',
    description: 'Cut or padded to three characters; empty becomes TAG.',
    initialValue: 'WBK',
  );

  return _LogStage(
    actions: {
      'PLog.d (debug)': () => PLog.d(message, tag: tag),
      'PLog.e (error)': () => PLog.e(message, tag: tag),
      'PLog.t (trace)': () => PLog.t(message, tag: tag),
    },
  );
}

/// The samples that [PLog] brings along, to check how a console shows them.
@widgetbook.UseCase(name: 'Built-in Demos', type: PLog)
Widget buildPLogBuiltInDemos(BuildContext context) => const _LogStage(
  actions: {
    'PLog.demo': PLog.demo,
    'PLog.demoColor': PLog.demoColor,
    'PLog.demoProperties': PLog.demoProperties,
  },
);

/// One button for each of [actions], named by its key.
class _LogStage extends StatefulWidget {
  const new({required this.actions});

  final Map<String, VoidCallback> actions;

  @override
  State<_LogStage> createState() => _LogStageState();
}

class _LogStageState extends State<_LogStage> {
  String? _lastAction;
  int _count = 0;

  void _run(String name, VoidCallback action) {
    action();
    setState(() {
      _lastAction = name;
      _count++;
    });
  }

  @override
  Widget build(BuildContext context) => _Stage(
    children: [
      const Text(
        'The output goes to the debug console, not to the screen.',
        textAlign: TextAlign.center,
      ),
      for (final MapEntry(key: name, value: action) in widget.actions.entries)
        FilledButton(onPressed: () => _run(name, action), child: Text(name)),
      Text(
        _lastAction == null
            ? 'Nothing logged yet'
            : '$_count logged, last by $_lastAction',
      ),
    ],
  );
}

/// Scrolling backdrop that supplies the [Material] ancestor and a bounded
/// width.
class _Stage extends StatelessWidget {
  const new({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: children,
          ),
        ),
      ),
    ),
  );
}
