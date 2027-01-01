// programs/widgetbook_workspace/lib/packages/status_bar_visibility_abstract/status_bar_visibility_abstract.usecase.dart

import 'package:demo/demo.dart' show StatusBarVisibilityDemo;
import 'package:material_ui/material_ui.dart';
import 'package:status_bar_visibility_abstract/status_bar_visibility_abstract.dart'
    show StatusBarVisibilityAbstract;
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/status_bar_visibility_abstract/simulated_status_bar.dart'
    show SimulatedStatusBar;

/// The [StatusBarVisibilityAbstract] contract, played out by a simulation
/// that behaves the same on every platform.
///
/// Turn the knob off to see what a platform without a status bar reports.
@widgetbook.UseCase(name: 'Simulated', type: StatusBarVisibilityAbstract)
Widget buildStatusBarVisibilityAbstractSimulated(BuildContext context) {
  final isSupported = context.knobs.boolean(
    label: 'Platform is supported',
    initialValue: true,
  );

  return _SimulationHost(
    // Each answer to the knob is a different platform, starting afresh.
    key: ValueKey(isSupported),
    isSupported: isSupported,
  );
}

/// Keeps one [SimulatedStatusBar] for as long as the use case is shown.
class _SimulationHost extends StatefulWidget {
  const new({required this.isSupported, super.key});

  final bool isSupported;

  @override
  State<_SimulationHost> createState() => _SimulationHostState();
}

class _SimulationHostState extends State<_SimulationHost> {
  late final SimulatedStatusBar _statusBar = SimulatedStatusBar(
    isSupported: widget.isSupported,
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: SingleChildScrollView(
        child: StatusBarVisibilityDemo(controller: _statusBar),
      ),
    ),
  );
}
