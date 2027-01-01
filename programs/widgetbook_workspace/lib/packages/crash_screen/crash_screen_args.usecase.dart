// programs/widgetbook_workspace/lib/packages/crash_screen/crash_screen_args.usecase.dart

import 'package:crash_screen/crash_screen.dart'
    show CrashScreen, CrashScreenArgs;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/crash_screen/class_stage.dart'
    show ClassStage, FactCard;

/// [CrashScreenArgs] carried to a [CrashScreen], as a router would do.
@widgetbook.UseCase(name: 'Route Arguments', type: CrashScreenArgs)
Widget buildCrashScreenArgsRouteArguments(BuildContext context) =>
    const _ArgsDemo();

/// Opens a [CrashScreen] with the args, and closes it again on resume.
class _ArgsDemo extends StatelessWidget {
  const new();

  Future<void> _open(BuildContext context) {
    final navigator = Navigator.of(context);

    return navigator.push<void>(
      MaterialPageRoute(
        settings: RouteSettings(
          name: CrashScreen.route,
          arguments: CrashScreenArgs(
            error: StateError('No element'),
            stackTrace: StackTrace.current,
            onResume: navigator.pop,
          ),
        ),
        builder: _buildScreen,
      ),
    );
  }

  static Widget _buildScreen(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments! as CrashScreenArgs;

    return CrashScreen(
      error: args.error,
      stackTrace: args.stackTrace,
      onResume: args.onResume,
    );
  }

  @override
  Widget build(BuildContext context) => ClassStage(
    children: [
      const FactCard(
        title: 'CrashScreenArgs',
        facts: {
          'error': 'StateError',
          'stackTrace': 'StackTrace.current',
          'onResume': 'closes the screen',
        },
      ),
      FilledButton(
        onPressed: () => _open(context),
        child: const Text('Open with these arguments'),
      ),
    ],
  );
}
