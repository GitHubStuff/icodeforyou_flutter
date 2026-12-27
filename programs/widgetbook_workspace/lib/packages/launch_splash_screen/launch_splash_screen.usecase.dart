// programs/widgetbook_workspace/lib/packages/launch_splash_screen/launch_splash_screen.usecase.dart

import 'package:launch_splash_screen/launch_splash_screen.dart'
    show LaunchSplashScreen, minimumTimeoutMargin;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// A launch whose timing and outcome are set with knobs.
///
/// Changing a knob starts the launch again.
@widgetbook.UseCase(name: 'Interactive', type: LaunchSplashScreen)
Widget buildLaunchSplashScreenInteractive(BuildContext context) {
  final splash = _durationKnob(
    context,
    label: 'Splash duration (ms)',
    initialMilliseconds: 1000,
  );
  final task = _durationKnob(
    context,
    label: 'Task duration (ms)',
    initialMilliseconds: 2500,
  );
  final timeout = _durationKnob(
    context,
    label: 'Timeout duration (ms)',
    initialMilliseconds: 4000,
    description:
        'Raised to the splash duration plus '
        '${minimumTimeoutMargin.inMilliseconds} ms when it is lower.',
  );
  final taskFails = context.knobs.boolean(label: 'Task fails');
  final shortestTimeout = splash + minimumTimeoutMargin;

  return _LaunchDemo(
    scenario: (
      splash: splash,
      task: task,
      timeout: timeout < shortestTimeout ? shortestTimeout : timeout,
      taskFails: taskFails,
    ),
  );
}

/// The task ends first, so the splash completes without a spinner.
@widgetbook.UseCase(name: 'Fast task', type: LaunchSplashScreen)
Widget buildLaunchSplashScreenFastTask(BuildContext context) {
  return const _LaunchDemo(
    scenario: (
      splash: Duration(seconds: 2),
      task: Duration(milliseconds: 500),
      timeout: Duration(seconds: 5),
      taskFails: false,
    ),
  );
}

/// The task outlasts the splash, so the spinner shows until it ends.
@widgetbook.UseCase(name: 'Slow task', type: LaunchSplashScreen)
Widget buildLaunchSplashScreenSlowTask(BuildContext context) {
  return const _LaunchDemo(
    scenario: (
      splash: Duration(seconds: 1),
      task: Duration(seconds: 4),
      timeout: Duration(seconds: 6),
      taskFails: false,
    ),
  );
}

/// The task outlasts the timeout, so the launch fails.
@widgetbook.UseCase(name: 'Timeout', type: LaunchSplashScreen)
Widget buildLaunchSplashScreenTimeout(BuildContext context) {
  return const _LaunchDemo(
    scenario: (
      splash: Duration(seconds: 1),
      task: Duration(seconds: 10),
      timeout: Duration(seconds: 3),
      taskFails: false,
    ),
  );
}

/// The task throws, so the launch fails before the splash has elapsed.
@widgetbook.UseCase(name: 'Failing task', type: LaunchSplashScreen)
Widget buildLaunchSplashScreenFailingTask(BuildContext context) {
  return const _LaunchDemo(
    scenario: (
      splash: Duration(seconds: 3),
      task: Duration(seconds: 1),
      timeout: Duration(seconds: 5),
      taskFails: true,
    ),
  );
}

Duration _durationKnob(
  BuildContext context, {
  required String label,
  required int initialMilliseconds,
  String? description,
}) {
  const longest = 6000;
  const step = 250;

  return Duration(
    milliseconds: context.knobs.int.slider(
      label: label,
      description: description,
      initialValue: initialMilliseconds,
      max: longest,
      divisions: longest ~/ step,
    ),
  );
}

/// The timing of a launch with one task, and whether that task throws.
typedef _Scenario = ({
  Duration splash,
  Duration task,
  Duration timeout,
  bool taskFails,
});

/// Runs [scenario], then reports which callback was called.
class _LaunchDemo extends StatefulWidget {
  const _LaunchDemo({required this.scenario});

  final _Scenario scenario;

  @override
  State<_LaunchDemo> createState() => _LaunchDemoState();
}

class _LaunchDemoState extends State<_LaunchDemo> {
  /// Keys the splash, so each run gets a new one.
  int _run = 0;

  /// The callback that ended the current run, or `null` while it is running.
  String? _outcome;

  @override
  void didUpdateWidget(_LaunchDemo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scenario != widget.scenario) _reset();
  }

  void _reset() {
    _run++;
    _outcome = null;
  }

  void _finish(String outcome) => setState(() => _outcome = outcome);

  Future<void> _runTask() async {
    final scenario = widget.scenario;

    await Future<void>.delayed(scenario.task);
    if (scenario.taskFails) throw StateError('The launch task failed');
  }

  @override
  Widget build(BuildContext context) {
    final outcome = _outcome;
    if (outcome != null) {
      return _OutcomePanel(
        outcome: outcome,
        onRestart: () => setState(_reset),
      );
    }

    return LaunchSplashScreen(
      key: ValueKey<int>(_run),
      splashDuration: widget.scenario.splash,
      timeoutDuration: widget.scenario.timeout,
      backgroundTasks: [_runTask],
      spinner: const CircularProgressIndicator(color: Colors.white),
      onCompleted: (_) => _finish('onCompleted'),
      onFailure: (_, error, _) => _finish('onFailure\n$error'),
      child: const _SplashContent(),
    );
  }
}

/// A logo near the top of a black backdrop, clear of the centered spinner.
class _SplashContent extends StatelessWidget {
  const _SplashContent();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Colors.black,
      child: Align(
        alignment: Alignment(0, -0.5),
        child: FlutterLogo(size: 128),
      ),
    );
  }
}

/// Stands in for the screen that an app would navigate to.
class _OutcomePanel extends StatelessWidget {
  const _OutcomePanel({required this.outcome, required this.onRestart});

  final String outcome;

  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              Text(outcome, textAlign: TextAlign.center),
              FilledButton(
                onPressed: onRestart,
                child: const Text('Launch again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
