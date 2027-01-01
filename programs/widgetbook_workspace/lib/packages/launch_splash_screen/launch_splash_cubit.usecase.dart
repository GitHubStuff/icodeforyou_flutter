// programs/widgetbook_workspace/lib/packages/launch_splash_screen/launch_splash_cubit.usecase.dart

import 'dart:async' show Completer, unawaited;

import 'package:flutter_bloc/flutter_bloc.dart' show BlocBuilder;
import 'package:launch_splash_screen/launch_splash_screen.dart'
    show
        LaunchSplashCompleted,
        LaunchSplashCubit,
        LaunchSplashFailed,
        LaunchSplashShowing,
        LaunchSplashState,
        LaunchSplashWaiting;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/launch_splash_screen/class_stage.dart'
    show ClassStage, FactCard;

const Duration _splash = Duration(seconds: 2);
const Duration _timeout = Duration(seconds: 15);

/// [LaunchSplashCubit] with one task, which the buttons finish or fail.
@widgetbook.UseCase(name: 'Interactive', type: LaunchSplashCubit)
Widget buildLaunchSplashCubitInteractive(BuildContext context) =>
    const _CubitDemo();

/// Every [LaunchSplashState] and what it stands for.
@widgetbook.UseCase(name: 'Gallery', type: LaunchSplashState)
Widget buildLaunchSplashStateGallery(BuildContext context) {
  final states = [
    const LaunchSplashShowing(),
    const LaunchSplashWaiting(),
    const LaunchSplashCompleted(),
    LaunchSplashFailed(StateError('No connection'), StackTrace.empty),
  ];

  return ClassStage(children: [for (final state in states) _StateCard(state)]);
}

class _CubitDemo extends StatefulWidget {
  const new();

  @override
  State<_CubitDemo> createState() => _CubitDemoState();
}

class _CubitDemoState extends State<_CubitDemo> {
  final Completer<void> _task = Completer();

  late final LaunchSplashCubit _cubit = LaunchSplashCubit(
    splashDuration: _splash,
    timeoutDuration: _timeout,
    tasks: [() => _task.future],
  );

  bool _isStarted = false;

  @override
  void dispose() {
    unawaited(_cubit.close());
    super.dispose();
  }

  void _start() {
    _cubit.start();
    setState(() => _isStarted = true);
  }

  void _finish() => setState(_task.complete);

  void _fail() =>
      setState(() => _task.completeError(StateError('The task failed')));

  @override
  Widget build(BuildContext context) {
    final isTaskRunning = _isStarted && !_task.isCompleted;

    return ClassStage(
      children: [
        Text('Splash ${_splash.inSeconds} s, timeout ${_timeout.inSeconds} s'),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton(
              onPressed: _isStarted ? null : _start,
              child: const Text('start'),
            ),
            FilledButton.tonal(
              onPressed: isTaskRunning ? _finish : null,
              child: const Text('Finish the task'),
            ),
            OutlinedButton(
              onPressed: isTaskRunning ? _fail : null,
              child: const Text('Fail the task'),
            ),
          ],
        ),
        BlocBuilder<LaunchSplashCubit, LaunchSplashState>(
          bloc: _cubit,
          builder: (context, state) => _StateCard(state),
        ),
      ],
    );
  }
}

/// A [state] and its meaning.
class _StateCard extends StatelessWidget {
  const new(this.state);

  final LaunchSplashState state;

  @override
  Widget build(BuildContext context) => switch (state) {
    LaunchSplashShowing() => const FactCard(
      title: 'LaunchSplashShowing',
      facts: {'meaning': 'the splash time has not passed yet'},
    ),
    LaunchSplashWaiting() => const FactCard(
      title: 'LaunchSplashWaiting',
      facts: {'meaning': 'the splash time passed, a task still runs'},
    ),
    LaunchSplashCompleted() => const FactCard(
      title: 'LaunchSplashCompleted',
      facts: {'meaning': 'the splash time passed and every task is done'},
    ),
    LaunchSplashFailed(:final error) => FactCard(
      title: 'LaunchSplashFailed',
      facts: {'meaning': 'a task failed or took too long', 'error': error},
    ),
  };
}
