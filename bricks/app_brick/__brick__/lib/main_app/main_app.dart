// programs/{{name.snakeCase()}}/lib/main_app/main_app.dart

import 'package:flutter_bloc/flutter_bloc.dart' show BlocProvider;
import 'package:material_ui/material_ui.dart';
import 'package:{{name.snakeCase()}}/home/home_screen.dart' show HomeScreen;
import 'package:{{name.snakeCase()}}/startup/startup_cubit.dart' show StartupCubit;
import 'package:{{name.snakeCase()}}/startup/startup_gate.dart' show StartupGate;
import 'package:{{name.snakeCase()}}/startup/startup_task.dart' show StartupTask;

/// The root widget, with the start-up sequence in front of [HomeScreen].
class MainApp extends StatelessWidget {
  /// Creates the app, which runs [tasks] before [HomeScreen] shows.
  const MainApp({required this.tasks, super.key});

  /// The work to finish before [HomeScreen] shows.
  final List<StartupTask> tasks;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<StartupCubit>(
      create: (_) => StartupCubit(tasks: tasks)..start(),
      child: const MaterialApp(home: StartupGate(child: HomeScreen())),
    );
  }
}
