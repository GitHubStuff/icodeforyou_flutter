// programs/widgetbook_workspace/lib/packages/demo/spin_widget_demo.usecase.dart

import 'package:demo/demo.dart' show SpinWidgetDemo;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// [SpinWidgetDemo] with its own buttons and speed slider.
@widgetbook.UseCase(name: 'Default', type: SpinWidgetDemo)
Widget buildSpinWidgetDemoDefault(BuildContext context) =>
    const Material(child: SpinWidgetDemo());
