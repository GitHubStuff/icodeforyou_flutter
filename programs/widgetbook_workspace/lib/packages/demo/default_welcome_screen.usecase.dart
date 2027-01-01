// programs/widgetbook_workspace/lib/packages/demo/default_welcome_screen.usecase.dart

import 'package:demo/demo.dart' show DefaultWelcomeScreen;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// [DefaultWelcomeScreen] filling the space it is given.
@widgetbook.UseCase(name: 'Default', type: DefaultWelcomeScreen)
Widget buildDefaultWelcomeScreenDefault(BuildContext context) =>
    const DefaultWelcomeScreen();
