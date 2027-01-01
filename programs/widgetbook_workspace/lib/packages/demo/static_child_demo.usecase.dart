// programs/widgetbook_workspace/lib/packages/demo/static_child_demo.usecase.dart

import 'package:demo/demo.dart' show StaticChildDemo, ToastButton;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// [StaticChildDemo], a whole app with one button that shows a toast.
@widgetbook.UseCase(name: 'Default', type: StaticChildDemo)
Widget buildStaticChildDemoDefault(BuildContext context) =>
    const StaticChildDemo();

/// [ToastButton] on its own, showing its toast over the use case.
@widgetbook.UseCase(name: 'Default', type: ToastButton)
Widget buildToastButtonDefault(BuildContext context) =>
    const Material(child: Center(child: ToastButton()));
