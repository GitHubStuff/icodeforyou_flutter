// programs/{{name.snakeCase()}}/lib/startup/startup_task.dart

/// One piece of work that must finish before the app starts.
class StartupTask {
  /// Creates a task called [name] that does its work in [run].
  const StartupTask({required this.name, required this.run});

  /// Shown to the user if this task fails.
  final String name;

  /// Does the work. The task fails if this throws.
  final Future<void> Function() run;
}
