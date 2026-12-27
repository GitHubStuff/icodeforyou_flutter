// programs/widgetbook_workspace/lib/packages/splash_widget/splash_widget.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:splash_widget/splash_widget.dart' show SplashWidget;
import 'package:status_bar_visibility/status_bar_visibility.dart'
    show StatusBarVisibility;
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// Interactive [SplashWidget] with a duration knob. Tap to replay.
@widgetbook.UseCase(name: 'Interactive', type: SplashWidget)
Widget buildSplashWidgetInteractive(BuildContext context) {
  final milliseconds = context.knobs.int.slider(
    label: 'Duration (ms)',
    initialValue: 1250,
    min: 250,
    max: 5000,
    divisions: 19,
  );
  return _TapToReplay(duration: Duration(milliseconds: milliseconds));
}

/// Plays the splash, and plays it again on every tap.
class _TapToReplay extends StatefulWidget {
  const _TapToReplay({required this.duration});

  final Duration duration;

  @override
  State<_TapToReplay> createState() => _TapToReplayState();
}

class _TapToReplayState extends State<_TapToReplay> {
  /// The gap between the logo and each end of the shortest side.
  static const double _inset = 24;

  int _plays = 0;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => setState(() => _plays++),
    child: LayoutBuilder(
      builder: (context, constraints) => SplashWidget(
        key: ValueKey(_plays),
        splashContent: FlutterLogo(
          size: constraints.biggest.shortestSide - _inset * 2,
        ),
        duration: widget.duration,
        statusBarVisibility: StatusBarVisibility(),
        onCompleted: () {},
      ),
    ),
  );
}
