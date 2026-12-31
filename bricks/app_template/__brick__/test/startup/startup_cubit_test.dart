// programs/{{name.snakeCase()}}/test/startup/startup_cubit_test.dart

import 'dart:async' show Completer, unawaited;

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:{{name.snakeCase()}}/startup/startup_cubit.dart' show StartupCubit;
import 'package:{{name.snakeCase()}}/startup/startup_durations.dart' show StartupDurations;
import 'package:{{name.snakeCase()}}/startup/startup_state.dart';
import 'package:{{name.snakeCase()}}/startup/startup_task.dart' show StartupTask;

const _splash = Duration(seconds: 3);
const _spinner = Duration(seconds: 5);
const _tick = Duration(milliseconds: 1);

StartupTask _task(Duration duration, {String name = 'task'}) =>
    StartupTask(name: name, run: () => Future<void>.delayed(duration));

StartupTask _failing(Duration duration, {String name = 'broken'}) =>
    StartupTask(
      name: name,
      run: () => Future<void>.delayed(duration, () => throw Exception(name)),
    );

class _RecordingCubit extends StartupCubit {
  _RecordingCubit(List<StartupTask> tasks)
    : super(
        tasks: tasks,
        durations: const StartupDurations(splash: _splash, spinner: _spinner),
      );

  final errors = <Object>[];

  @override
  void onError(Object error, StackTrace stackTrace) {
    errors.add(error);
    super.onError(error, stackTrace);
  }
}

/// Starts [tasks] in fake time and hands the cubit to [body].
void _run(
  List<StartupTask> tasks,
  void Function(FakeAsync async, _RecordingCubit cubit, List<Type> emitted)
  body,
) {
  fakeAsync((async) {
    final cubit = _RecordingCubit(tasks);
    final emitted = <Type>[];
    cubit.stream.listen((state) => emitted.add(state.runtimeType));
    cubit.start();
    async.flushMicrotasks();
    body(async, cubit, emitted);
    unawaited(cubit.close());
    async.flushMicrotasks();
  });
}

void main() {
  group('StartupCubit', () {
    test('shows the splash and runs nothing before start', () {
      var ran = false;
      final cubit = StartupCubit(
        tasks: [StartupTask(name: 'task', run: () async => ran = true)],
      );
      expect(cubit.state, isA<StartupSplash>());
      expect(ran, isFalse);
      unawaited(cubit.close());
    });

    test('waits for the full splash when tasks finish early', () {
      _run([_task(_tick)], (async, cubit, emitted) {
        async.elapse(_splash - _tick);
        expect(cubit.state, isA<StartupSplash>());
        async.elapse(_tick);
        expect(emitted, [StartupReady]);
      });
    });

    test('starts the app after the splash when there are no tasks', () {
      _run([], (async, cubit, emitted) {
        async.elapse(_splash);
        expect(emitted, [StartupReady]);
      });
    });

    test('starts the app when tasks finish exactly as the splash ends', () {
      _run([_task(_splash)], (async, cubit, emitted) {
        async.elapse(_splash);
        expect(cubit.state, isA<StartupReady>());
      });
    });

    test('ends the spinner as soon as the tasks finish', () {
      _run([_task(_splash + _tick * 2)], (async, cubit, emitted) {
        async.elapse(_splash + _tick);
        expect(emitted, [StartupSpinner]);
        async.elapse(_tick);
        expect(emitted, [StartupSpinner, StartupReady]);
        expect(async.pendingTimers, isEmpty);
      });
    });

    test('runs tasks at the same time and waits for the slowest', () {
      final slow = _splash + const Duration(seconds: 1);
      _run([_task(slow), _task(slow), _task(_tick)], (async, cubit, emitted) {
        async.elapse(slow - _tick);
        expect(cubit.state, isA<StartupSpinner>());
        async.elapse(_tick);
        expect(cubit.state, isA<StartupReady>());
      });
    });

    test('times out when the spinner ends, and ignores late tasks', () {
      _run([_task(const Duration(minutes: 1))], (async, cubit, emitted) {
        async.elapse(_splash + _spinner - _tick);
        expect(cubit.state, isA<StartupSpinner>());
        async.elapse(_tick);
        expect(cubit.state, isA<StartupTimedOut>());
        async.elapse(const Duration(minutes: 2));
        expect(emitted, [StartupSpinner, StartupTimedOut]);
      });
    });

    test('stops at once when a task fails during the splash', () {
      _run([_failing(_tick), _task(_tick * 2)], (async, cubit, emitted) {
        async.elapse(_tick);
        expect(
          cubit.state,
          isA<StartupFailed>().having((s) => s.taskName, 'name', 'broken'),
        );
        expect(cubit.errors, hasLength(1));
        async.elapse(const Duration(minutes: 1));
        expect(emitted, [StartupFailed]);
      });
    });

    test('stops at once when a task fails during the spinner', () {
      _run([_failing(_splash + _tick)], (async, cubit, emitted) {
        async.elapse(_splash + _tick);
        expect(emitted, [StartupSpinner, StartupFailed]);
        expect(async.pendingTimers, isEmpty);
      });
    });

    test('stops when a task throws before its first await', () {
      final task = StartupTask(name: 'sync', run: () => throw StateError('x'));
      _run([task], (async, cubit, emitted) {
        async.elapse(const Duration(minutes: 1));
        expect(emitted, [StartupFailed]);
      });
    });

    test('reports only the first failure', () {
      _run(
        [_failing(_tick, name: 'first'), _failing(_tick * 2, name: 'second')],
        (async, cubit, emitted) {
          async.elapse(const Duration(minutes: 1));
          expect((cubit.state as StartupFailed).taskName, 'first');
          expect(cubit.errors, hasLength(1));
        },
      );
    });

    test('runs the tasks once when started twice', () {
      var runs = 0;
      final task = StartupTask(name: 'count', run: () async => runs++);
      _run([task], (async, cubit, emitted) {
        cubit.start();
        async.elapse(const Duration(minutes: 1));
        expect(runs, 1);
        expect(emitted, [StartupReady]);
      });
    });

    for (final (phase, elapsed) in [
      ('splash', _tick),
      ('spinner', _splash + _tick),
    ]) {
      test('cancels its timer when closed during the $phase', () {
        final done = Completer<void>();
        final task = StartupTask(name: 'open', run: () => done.future);
        _run([task], (async, cubit, emitted) {
          async.elapse(elapsed);
          final before = [...emitted];
          unawaited(cubit.close());
          expect(async.pendingTimers, isEmpty);
          done.complete();
          async.elapse(const Duration(minutes: 1));
          expect(emitted, before);
          expect(cubit.errors, isEmpty);
        });
      });
    }
  });
}
