// programs/test_app/lib/main_app/main_app.dart

import 'package:flutter_bloc/flutter_bloc.dart' show BlocProvider;
import 'package:material_ui/material_ui.dart';
import 'package:test_app/destinations/home_screen/home_screen.dart' show HomeScreen;
import 'package:test_app/startup/startup_cubit.dart' show StartupCubit;
import 'package:test_app/startup/startup_gate.dart' show StartupGate;
import 'package:test_app/startup/startup_task.dart' show StartupTask;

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
