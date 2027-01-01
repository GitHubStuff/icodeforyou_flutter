// programs/widgetbook_workspace/lib/packages/demo/make_status_bar_ready.usecase.dart

import 'package:demo/demo.dart' show MakeStatusBarReady;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// [MakeStatusBarReady] on the real status bar.
///
/// Only Android and iOS can hide theirs; anywhere else the demo reports that
/// the platform is not supported.
@widgetbook.UseCase(name: 'Default', type: MakeStatusBarReady)
Widget buildMakeStatusBarReadyDefault(BuildContext context) =>
    const Scaffold(body: MakeStatusBarReady());
