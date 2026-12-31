// programs/{{name.snakeCase()}}/lib/startup/startup_state.dart

/// Where the start-up sequence is now.
sealed class StartupState {
  const StartupState();
}

/// The splash is showing while the tasks run.
final class StartupSplash extends StartupState {
  /// Creates the splash state.
  const StartupSplash();
}

/// The splash has ended and the tasks are still running.
final class StartupSpinner extends StartupState {
  /// Creates the spinner state.
  const StartupSpinner();
}

/// The sequence is over, and its state will not change again.
sealed class StartupEnded extends StartupState {
  const StartupEnded();
}

/// Every task finished in time, so the app can start.
final class StartupReady extends StartupEnded {
  /// Creates the ready state.
  const StartupReady();
}

/// The spinner's time ran out before the tasks finished.
final class StartupTimedOut extends StartupEnded {
  /// Creates the timed-out state.
  const StartupTimedOut();
}

/// A task failed, which stops the whole start-up.
final class StartupFailed extends StartupEnded {
  /// Creates the failed state for the task called [taskName].
  const StartupFailed({required this.taskName});

  /// The name of the task that failed.
  final String taskName;
}
