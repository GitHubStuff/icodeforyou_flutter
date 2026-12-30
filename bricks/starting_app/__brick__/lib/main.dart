// lib/main.dart

import 'package:flutter/widgets.dart';
import 'package:{{name.snakeCase()}}/main_app/main_app.dart' show MainApp;
import 'package:{{name.snakeCase()}}/main_app/startup_tasks.dart'
    show startupTasks;

void main() => runApp(const MainApp(tasks: startupTasks));
