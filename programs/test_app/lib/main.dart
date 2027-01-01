// programs/test_app/lib/main.dart

import 'package:flutter/widgets.dart';
import 'package:status_bar_visibility_abstract/status_bar_visibility_abstract.dart'
    show StatusBarVisibilityAbstract;
import 'package:test_app/main_app/configure_dependencies.dart'
    show configureDependencies, getIt;
import 'package:test_app/main_app/material_app_router.dart'
    show MaterialAppRouter;

//void main() => runApp(const MainApp(tasks: startupTasks));

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies();
  // Hide the status bar, so splash screen is on black background
  await getIt<StatusBarVisibilityAbstract>().initialize(isHidden: true);
  runApp(const MaterialAppRouter());
}
