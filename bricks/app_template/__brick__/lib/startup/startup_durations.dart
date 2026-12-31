// programs/{{name.snakeCase()}}/lib/startup/startup_durations.dart

/// How long each start-up screen may stay up.
class StartupDurations {
  /// Creates the durations, with defaults that suit most apps.
  const StartupDurations({
    this.splash = const Duration(milliseconds: 2500),
    this.spinner = const Duration(seconds: 10),
  });

  /// How long the splash always shows, even if the tasks finish early.
  final Duration splash;

  /// The longest the spinner shows before start-up times out.
  final Duration spinner;
}
