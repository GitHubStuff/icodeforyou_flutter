// programs/{{name.snakeCase()}}/lib/main_demo.dart

import 'package:flutter_bloc/flutter_bloc.dart' show BlocProvider;
import 'package:material_ui/material_ui.dart';
import 'package:{{name.snakeCase()}}/startup/startup_cubit.dart' show StartupCubit;
import 'package:{{name.snakeCase()}}/startup/startup_durations.dart' show StartupDurations;
import 'package:{{name.snakeCase()}}/startup/startup_gate.dart' show StartupGate;
import 'package:{{name.snakeCase()}}/startup/startup_task.dart' show StartupTask;

/// Run with `flutter run -t lib/main_demo.dart` to watch each path.
void main() => runApp(const MaterialApp(home: DemoMenu()));

const _durations = StartupDurations(spinner: Duration(seconds: 4));

final _scenarios = <String, StartupTask>{
  'Tasks finish during the splash': _fakeTask(seconds: 1),
  'Tasks finish during the spinner': _fakeTask(seconds: 4),
  'Tasks take too long': _fakeTask(seconds: 30),
  'A task fails': _fakeTask(seconds: 1, fails: true),
};

StartupTask _fakeTask({required int seconds, bool fails = false}) {
  return StartupTask(
    name: 'Fake task',
    run: () async {
      await Future<void>.delayed(Duration(seconds: seconds));
      if (fails) throw Exception('Fake failure');
    },
  );
}

/// Lists the ways the start-up sequence can go.
class DemoMenu extends StatelessWidget {
  /// Creates the menu.
  const DemoMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Start-up demo')),
      body: ListView(
        children: [
          for (final MapEntry(key: title, value: task) in _scenarios.entries)
            ListTile(title: Text(title), onTap: () => _play(context, task)),
        ],
      ),
    );
  }

  Future<void> _play(BuildContext context, StartupTask task) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) {
            return StartupCubit(tasks: [task], durations: _durations)..start();
          },
          child: const StartupGate(
            child: Scaffold(body: Center(child: Text('App started'))),
          ),
        ),
      ),
    );
  }
}
