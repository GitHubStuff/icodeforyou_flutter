// programs/{{name.snakeCase()}}/lib/startup/startup_cubit.dart

import 'dart:async' show Timer, unawaited;

import 'package:flutter_bloc/flutter_bloc.dart' show Cubit;
import 'package:{{name.snakeCase()}}/startup/startup_durations.dart' show StartupDurations;
import 'package:{{name.snakeCase()}}/startup/startup_state.dart';
import 'package:{{name.snakeCase()}}/startup/startup_task.dart' show StartupTask;

/// Runs the start-up tasks underneath the splash and spinner screens.
class StartupCubit extends Cubit<StartupState> {
  /// Creates the sequence. Nothing runs until [start] is called.
  StartupCubit({
    required List<StartupTask> tasks,
    this.durations = const StartupDurations(),
  }) : _tasks = List.unmodifiable(tasks),
       _unfinishedCount = tasks.length,
       super(const StartupSplash());

  /// How long the splash and the spinner may show.
  final StartupDurations durations;

  final List<StartupTask> _tasks;
  int _unfinishedCount;
  Timer? _timer;

  bool get _isOver => isClosed || state is StartupEnded;

  /// Starts the splash timer and runs all tasks at the same time.
  ///
  /// Calling this again does nothing.
  void start() {
    if (_timer != null || _isOver) return;
    _timer = Timer(durations.splash, _onSplashEnded);
    for (final task in _tasks) {
      unawaited(_run(task));
    }
  }

  Future<void> _run(StartupTask task) async {
    try {
      await task.run();
    } on Object catch (error, stackTrace) {
      _onTaskFailed(task, error, stackTrace);
      return;
    }
    _onTaskFinished();
  }

  void _onSplashEnded() {
    if (_unfinishedCount == 0) {
      _end(const StartupReady());
      return;
    }
    emit(const StartupSpinner());
    _timer = Timer(durations.spinner, () => _end(const StartupTimedOut()));
  }

  void _onTaskFinished() {
    _unfinishedCount--;
    if (_unfinishedCount == 0 && state is StartupSpinner) {
      _end(const StartupReady());
    }
  }

  void _onTaskFailed(StartupTask task, Object error, StackTrace stackTrace) {
    if (_isOver) return;
    addError(error, stackTrace);
    _end(StartupFailed(taskName: task.name));
  }

  void _end(StartupEnded endState) {
    if (_isOver) return;
    _timer?.cancel();
    emit(endState);
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
