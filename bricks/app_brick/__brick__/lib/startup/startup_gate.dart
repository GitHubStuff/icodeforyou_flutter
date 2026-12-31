// programs/{{name.snakeCase()}}/lib/startup/startup_gate.dart

import 'package:flutter_bloc/flutter_bloc.dart' show BlocBuilder;
import 'package:material_ui/material_ui.dart';
import 'package:{{name.snakeCase()}}/startup/default_splash_art.dart' show DefaultSplashArt;
import 'package:{{name.snakeCase()}}/startup/spinner_screen.dart' show SpinnerScreen;
import 'package:{{name.snakeCase()}}/startup/startup_cubit.dart' show StartupCubit;
import 'package:{{name.snakeCase()}}/startup/startup_state.dart';
import 'package:{{name.snakeCase()}}/startup/stopped_screen.dart' show StoppedScreen;

/// Shows the screen for each [StartupState], then [child] once ready.
class StartupGate extends StatelessWidget {
  /// Creates a gate in front of [child].
  const StartupGate({
    required this.child,
    this.splash = const DefaultSplashArt(),
    this.spinner = const SpinnerScreen(),
    super.key,
  });

  /// Shown for the whole splash duration.
  final Widget splash;

  /// Shown after [splash] while tasks are still running.
  final Widget spinner;

  /// The app itself, shown when start-up succeeds.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StartupCubit, StartupState>(
      builder: (context, state) => switch (state) {
        StartupSplash() => splash,
        StartupSpinner() => spinner,
        StartupReady() => child,
        StartupTimedOut() => const StoppedScreen(
          message: 'Starting the app took too long.',
        ),
        StartupFailed(:final taskName) => StoppedScreen(
          message: 'The app could not start. Failed step: $taskName.',
        ),
      },
    );
  }
}
