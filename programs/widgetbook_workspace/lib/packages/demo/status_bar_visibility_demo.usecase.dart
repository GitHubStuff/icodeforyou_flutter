// programs/widgetbook_workspace/lib/packages/demo/status_bar_visibility_demo.usecase.dart

import 'package:demo/demo.dart' show StatusBarVisibilityDemo;
import 'package:material_ui/material_ui.dart';
import 'package:status_bar_visibility_abstract/status_bar_visibility_abstract.dart'
    show StatusBarVisibilityAbstract;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/status_bar_visibility_abstract/simulated_status_bar.dart'
    show SimulatedStatusBar;

/// [StatusBarVisibilityDemo] on a simulated status bar.
@widgetbook.UseCase(name: 'Simulated', type: StatusBarVisibilityDemo)
Widget buildStatusBarVisibilityDemoSimulated(BuildContext context) =>
    const _SimulationHost();

/// Keeps one status bar for as long as the use case is shown.
class _SimulationHost extends StatefulWidget {
  const new();

  @override
  State<_SimulationHost> createState() => _SimulationHostState();
}

class _SimulationHostState extends State<_SimulationHost> {
  final StatusBarVisibilityAbstract _statusBar = SimulatedStatusBar(
    isSupported: true,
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
