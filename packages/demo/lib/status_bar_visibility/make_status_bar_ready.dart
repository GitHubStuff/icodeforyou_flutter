// packages/demo/lib/status_bar_visibility/make_status_bar_ready.dart

import 'package:demo/status_bar_visibility/status_bar_visibility_demo.dart'
    show StatusBarVisibilityDemo;
import 'package:material_ui/material_ui.dart';
import 'package:status_bar_visibility/status_bar_visibility.dart'
    show StatusBarVisibility;

/// Supplies a [StatusBarVisibilityDemo] with the real platform controller.
///
/// Creates one [StatusBarVisibility] for its lifetime and hands it to a
/// centred [StatusBarVisibilityDemo]. It does not initialize the
/// controller: initialization is one of the calls the demo exists to
/// exercise, from its Initialize button.
///
/// Use it where the host has no controller of its own to pass in. Like the
/// demo it wraps, it must be placed under a [Scaffold].
class MakeStatusBarReady extends StatefulWidget {
  /// Creates the widget.
  const MakeStatusBarReady({super.key});

  @override
  State<MakeStatusBarReady> createState() => _MakeStatusBarReadyState();
}

class _MakeStatusBarReadyState extends State<MakeStatusBarReady> {
  /// Held in state so the same controller survives rebuilds.
  final StatusBarVisibility _visibility = StatusBarVisibility();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: StatusBarVisibilityDemo(controller: _visibility),
    );
  }
}
