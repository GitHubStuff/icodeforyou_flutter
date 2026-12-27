// programs/widgetbook_workspace/lib/packages/crash_screen/crash_screen.usecase.dart
import 'package:crash_screen/crash_screen.dart' show CrashScreen;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const String _defaultError = 'Bad state: No element';

/// Every optional part of the screen on a knob.
@widgetbook.UseCase(name: 'Interactive', type: CrashScreen)
Widget buildCrashScreenInteractive(BuildContext context) {
  final error = context.knobs.string(
    label: 'Error',
    initialValue: _defaultError,
    maxLines: 4,
  );
  final hasStackTrace = context.knobs.boolean(
    label: 'Has stack trace',
    initialValue: true,
  );
  final canReport = context.knobs.boolean(
    label: 'Can report',
    initialValue: true,
  );
  final canResume = context.knobs.boolean(
    label: 'Can resume',
    initialValue: true,
  );

  return CrashScreen(
    error: error,
    stackTrace: hasStackTrace ? _stackTrace(frames: 4) : null,
    onReport: canReport ? () => _announce(context, 'onReport') : null,
    onResume: canResume ? () => _announce(context, 'onResume') : null,
  );
}

/// Only the required error: no trace, and no way out.
@widgetbook.UseCase(name: 'Error Only', type: CrashScreen)
Widget buildCrashScreenErrorOnly(BuildContext context) {
  return const CrashScreen(error: _defaultError);
}

/// A trace taller than the screen scrolls between the title and buttons.
@widgetbook.UseCase(name: 'Long Stack Trace', type: CrashScreen)
Widget buildCrashScreenLongStackTrace(BuildContext context) {
  return CrashScreen(
    error: _defaultError,
    stackTrace: _stackTrace(frames: 80),
    onReport: () => _announce(context, 'onReport'),
    onResume: () => _announce(context, 'onResume'),
  );
}

/// A made-up trace, so the use cases look the same on every run.
StackTrace _stackTrace({required int frames}) {
  return StackTrace.fromString(
    [
      for (var frame = 0; frame < frames; frame++)
        '#$frame  Sample.call$frame (package:sample/sample.dart:$frame:1)',
    ].join('\n'),
  );
}

/// Confirms on screen that [callback] was called.
void _announce(BuildContext context, String callback) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('$callback called')),
  );
}
