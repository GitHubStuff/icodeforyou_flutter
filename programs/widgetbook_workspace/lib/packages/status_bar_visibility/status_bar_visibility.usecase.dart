// programs/widgetbook_workspace/lib/packages/status_bar_visibility/status_bar_visibility.usecase.dart

import 'package:demo/demo.dart' show StatusBarVisibilityDemo;
import 'package:material_ui/material_ui.dart';
import 'package:status_bar_visibility/status_bar_visibility.dart'
    show StatusBarVisibility;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// [StatusBarVisibility] on the real status bar.
///
/// Only Android and iOS can hide theirs; anywhere else every call reports
/// that the platform is not supported. The state belongs to the process, so
/// it is kept when the use case closes.
@widgetbook.UseCase(name: 'Interactive', type: StatusBarVisibility)
Widget buildStatusBarVisibilityInteractive(BuildContext context) => Scaffold(
  body: Center(
    child: SingleChildScrollView(
      child: StatusBarVisibilityDemo(controller: StatusBarVisibility()),
    ),
  ),
);
