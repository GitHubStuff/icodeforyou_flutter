// packages/splash_framework/lib/src/cubit/splash_cubit.dart

import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_bloc/flutter_bloc.dart';

import 'splash_state.dart';

/// A cubit that manages the lifecycle of the splash initialization process.
///
/// [SplashCubit] coordinates two parallel flows:
/// - A required minimum splash [duration].
/// - A set of asynchronous startup [tasks].
///
/// The cubit ensures the splash screen remains visible for at least
/// [duration] when the tasks succeed. If tasks take longer than the
/// duration, the cubit emits [SplashWaiting] so the UI can show a loading
/// indicator. When all tasks finish, it emits [SplashComplete]. If any task
/// fails, it emits [SplashError] straight away, without waiting for the
/// rest of the duration or for the other tasks.
///
/// This cubit is typically used by [SplashScreen] to drive its visual state.
final class SplashCubit extends Cubit<SplashState> {
  /// Creates a new [SplashCubit] with a required minimum [duration] and a
  /// list of asynchronous [tasks] to execute.
  ///
  /// The cubit begins in the [SplashRunning] state. Call [start] to begin
  /// executing tasks and managing the splash lifecycle.
  SplashCubit({required this.duration, required this.tasks})
    : super(const SplashRunning());

  /// The minimum amount of time the splash screen must remain visible.
  final Duration duration;

  /// A list of asynchronous startup tasks that must complete before the
  /// splash process can finish.
  ///
  /// Each task is a function returning a `Future<void>`. All tasks are
  /// executed concurrently using `Future.wait`.
  final List<Future<void> Function()> tasks;

  /// Starts the splash process by executing all tasks and enforcing the
  /// minimum [duration].
  ///
  /// Flow:
  /// - All [tasks] begin executing concurrently, invoked exactly once.
  /// - If every task completes within [duration], the cubit waits out the
  ///   rest of the duration and emits [SplashComplete].
  /// - If tasks are still running when the duration elapses,
  ///   [SplashWaiting] is emitted, then [SplashComplete] once they finish.
  /// - If any task fails, at any point and whether it throws synchronously
  ///   or completes with an error, [SplashError] is emitted at once with
  ///   the error and its stack trace. In debug builds the error is then
  ///   rethrown so programmer errors crash loudly at the throw site
  ///   instead of only rendering as a crash screen.
  ///
  /// Only the first failure is reported. Tasks that are still running when
  /// one fails are left to finish, and any error they raise afterwards is
  /// ignored.
  ///
  /// This method should be called once, typically immediately after cubit
  /// creation.
  Future<void> start() async {
    final minimumElapsed = Completer<void>();
    final minimumTimer = Timer(duration, minimumElapsed.complete);

    try {
      final tasksDone = _runTasks();

      if (await _completesFirst(tasksDone, minimumElapsed.future)) {
        await minimumElapsed.future;
      } else {
        _emitIfOpen(const SplashWaiting());
        await tasksDone;
      }

      _emitIfOpen(const SplashComplete());
    } on Object catch (error, stackTrace) {
      _emitIfOpen(SplashError(error, stackTrace));
      if (kDebugMode) {
        rethrow;
      }
    } finally {
      // Only still pending when a task failed before the duration elapsed.
      minimumTimer.cancel();
    }
  }

  /// Invokes every task and returns a future that completes when all of
  /// them have, or fails as soon as the first one does.
  ///
  /// `Future.sync` turns a task that throws synchronously into a failed
  /// future, so one such task cannot strand the futures of the tasks that
  /// were started before it.
  Future<void> _runTasks() => Future.wait<void>([
    for (final task in tasks) Future<void>.sync(task),
  ], eagerError: true);

  /// Whether [tasksDone] completes before [minimumElapsed].
  ///
  /// Fails with the task error if [tasksDone] fails first. Both futures
  /// are listened to from the start, which is what keeps an early task
  /// failure from surfacing as an unhandled error while the minimum
  /// duration is still running.
  Future<bool> _completesFirst(
    Future<void> tasksDone,
    Future<void> minimumElapsed,
  ) => Future.any<bool>([
    tasksDone.then((_) => true),
    minimumElapsed.then((_) => false),
  ]);

  /// Emits [state] unless the cubit has been closed.
  void _emitIfOpen(SplashState state) {
    if (!isClosed) {
      emit(state);
    }
  }
}
