// programs/widgetbook_workspace/lib/packages/extended_stateful_widget/extended_stateful_widget.usecase.dart

import 'package:extended_stateful_widget/extended_stateful_widget.dart'
    show ExtendedStatefulWidget;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' show UseCase;

/// Logs every hook as it fires. Turn the `Mounted` knob off and on to
/// dispose the state and create a new one.
@UseCase(name: 'Interactive', type: ExtendedStatefulWidgetShowcase)
Widget interactiveUseCase(BuildContext context) {
  final isMounted = context.knobs.boolean(
    label: 'Mounted',
    initialValue: true,
  );

  return ExtendedStatefulWidgetShowcase(
    title: 'All hooks',
    hint:
        'Resize the window, switch to another app and back, or change the '
        'system appearance. The newest event is at the top.',
    child: isMounted ? const _AllHooks() : const Text('Disposed'),
  );
}

/// Reads the laid-out size, which is not available during the first build.
@UseCase(name: 'afterFirstLayout', type: ExtendedStatefulWidgetShowcase)
Widget afterFirstLayoutUseCase(BuildContext context) {
  final isMounted = context.knobs.boolean(
    label: 'Mounted',
    initialValue: true,
  );

  return ExtendedStatefulWidgetShowcase(
    title: 'afterFirstLayout',
    hint:
        'Called once per state, however often it rebuilds. Turn the '
        'Mounted knob off and on to start again with a new state.',
    child: isMounted ? const _AfterFirstLayout() : const Text('Disposed'),
  );
}

/// Lists the lifecycle states received since the use case was opened.
@UseCase(
  name: 'didChangeAppLifecycleState',
  type: ExtendedStatefulWidgetShowcase,
)
Widget didChangeAppLifecycleStateUseCase(BuildContext context) {
  return const ExtendedStatefulWidgetShowcase(
    title: 'didChangeAppLifecycleState',
    hint: 'Switch to another app and back.',
    child: _AppLifecycleState(),
  );
}

/// Shows the size of the real window each time its metrics change.
@UseCase(name: 'didChangeMetrics', type: ExtendedStatefulWidgetShowcase)
Widget didChangeMetricsUseCase(BuildContext context) {
  return const ExtendedStatefulWidgetShowcase(
    title: 'didChangeMetrics',
    hint:
        'Resize the window or rotate the device. Widgetbook viewports do '
        'not trigger this hook, because the window itself stays the same.',
    child: _Metrics(),
  );
}

/// Shows the brightness of the platform each time it changes.
@UseCase(
  name: 'didChangePlatformBrightness',
  type: ExtendedStatefulWidgetShowcase,
)
Widget didChangePlatformBrightnessUseCase(BuildContext context) {
  return const ExtendedStatefulWidgetShowcase(
    title: 'didChangePlatformBrightness',
    hint:
        'Switch the system between light and dark mode. Widgetbook themes '
        'do not trigger this hook.',
    child: _PlatformBrightness(),
  );
}

/// Counts changes only; the initial value does not come through this hook.
@UseCase(
  name: 'didChangeTextScaleFactor',
  type: ExtendedStatefulWidgetShowcase,
)
Widget didChangeTextScaleFactorUseCase(BuildContext context) {
  return const ExtendedStatefulWidgetShowcase(
    title: 'didChangeTextScaleFactor',
    hint:
        'Change the system font size. The first report comes from '
        'initState, so there is one report more than there are changes.',
    child: _TextScaleFactorChanges(),
  );
}

/// Lists the text scale factors reported, starting with the initial one.
@UseCase(name: 'reportTextScaleFactor', type: ExtendedStatefulWidgetShowcase)
Widget reportTextScaleFactorUseCase(BuildContext context) {
  return const ExtendedStatefulWidgetShowcase(
    title: 'reportTextScaleFactor',
    hint:
        'The first value arrives during initState. Change the system font '
        'size to receive another. The Widgetbook text scale does not trigger '
        'this hook.',
    child: _TextScaleFactorReports(),
  );
}

/// Anchor widget for the [ExtendedStatefulWidget] use cases.
///
/// [ExtendedStatefulWidget] is a [State], not a [Widget], so Widgetbook
/// lists its use cases under this showcase instead.
class ExtendedStatefulWidgetShowcase extends StatelessWidget {
  /// Creates a showcase that presents [child] below [title] and [hint].
  const ExtendedStatefulWidgetShowcase({
    required this.title,
    required this.hint,
    required this.child,
    super.key,
  });

  /// The name of the hook on display.
  final String title;

  /// How to make the hook fire.
  final String hint;

  /// The widget whose state extends [ExtendedStatefulWidget].
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                Text(title, style: textTheme.titleLarge),
                Text(hint, style: textTheme.bodyMedium),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AllHooks extends StatefulWidget {
  const _AllHooks();

  @override
  State<_AllHooks> createState() => _AllHooksState();
}

class _AllHooksState extends ExtendedStatefulWidget<_AllHooks> {
  final List<String> _events = [];

  void _log(String event) => setState(() => _events.add(event));

  @override
  void afterFirstLayout(BuildContext context) => _log('afterFirstLayout');

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) =>
      _log('didChangeAppLifecycleState: ${state.name}');

  @override
  void didChangeMetrics() => _log('didChangeMetrics');

  @override
  void didChangePlatformBrightness() => _log('didChangePlatformBrightness');

  @override
  void didChangeTextScaleFactor() {
    _log('didChangeTextScaleFactor');
    super.didChangeTextScaleFactor();
  }

  @override
  void reportTextScaleFactor(double? textScaleFactor) =>
      _log('reportTextScaleFactor: $textScaleFactor');

  @override
  Widget build(BuildContext context) => _EventLog(events: _events);
}

class _AfterFirstLayout extends StatefulWidget {
  const _AfterFirstLayout();

  @override
  State<_AfterFirstLayout> createState() => _AfterFirstLayoutState();
}

class _AfterFirstLayoutState extends ExtendedStatefulWidget<_AfterFirstLayout> {
  int _calls = 0;
  Size? _size;

  @override
  void afterFirstLayout(BuildContext context) {
    setState(() {
      _calls++;
      _size = context.size;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ResultTile(label: 'Calls', value: '$_calls'),
        _ResultTile(
          label: 'Size at first layout',
          value: _size?.toDisplay() ?? 'Not laid out yet',
        ),
        OutlinedButton(
          onPressed: () => setState(() {}),
          child: const Text('Rebuild'),
        ),
      ],
    );
  }
}

class _AppLifecycleState extends StatefulWidget {
  const _AppLifecycleState();

  @override
  State<_AppLifecycleState> createState() => _AppLifecycleStateState();
}

class _AppLifecycleStateState
    extends ExtendedStatefulWidget<_AppLifecycleState> {
  final List<String> _events = [];

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) =>
      setState(() => _events.add(state.name));

  @override
  Widget build(BuildContext context) => _EventLog(events: _events);
}

class _Metrics extends StatefulWidget {
  const _Metrics();

  @override
  State<_Metrics> createState() => _MetricsState();
}

class _MetricsState extends ExtendedStatefulWidget<_Metrics> {
  int _changes = 0;

  @override
  void didChangeMetrics() => setState(() => _changes++);

  @override
  Widget build(BuildContext context) {
    final view = View.of(context);
    final size = view.physicalSize / view.devicePixelRatio;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ResultTile(label: 'Changes', value: '$_changes'),
        _ResultTile(label: 'Window size', value: size.toDisplay()),
      ],
    );
  }
}

class _PlatformBrightness extends StatefulWidget {
  const _PlatformBrightness();

  @override
  State<_PlatformBrightness> createState() => _PlatformBrightnessState();
}

class _PlatformBrightnessState
    extends ExtendedStatefulWidget<_PlatformBrightness> {
  int _changes = 0;

  @override
  void didChangePlatformBrightness() => setState(() => _changes++);

  @override
  Widget build(BuildContext context) {
    final dispatcher = View.of(context).platformDispatcher;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ResultTile(label: 'Changes', value: '$_changes'),
        _ResultTile(
          label: 'Platform brightness',
          value: dispatcher.platformBrightness.name,
        ),
      ],
    );
  }
}

class _TextScaleFactorChanges extends StatefulWidget {
  const _TextScaleFactorChanges();

  @override
  State<_TextScaleFactorChanges> createState() =>
      _TextScaleFactorChangesState();
}

class _TextScaleFactorChangesState
    extends ExtendedStatefulWidget<_TextScaleFactorChanges> {
  int _changes = 0;
  int _reports = 0;

  @override
  void didChangeTextScaleFactor() {
    super.didChangeTextScaleFactor();
    setState(() => _changes++);
  }

  @override
  void reportTextScaleFactor(double? textScaleFactor) =>
      setState(() => _reports++);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ResultTile(label: 'Changes', value: '$_changes'),
        _ResultTile(label: 'Reports', value: '$_reports'),
      ],
    );
  }
}

class _TextScaleFactorReports extends StatefulWidget {
  const _TextScaleFactorReports();

  @override
  State<_TextScaleFactorReports> createState() =>
      _TextScaleFactorReportsState();
}

class _TextScaleFactorReportsState
    extends ExtendedStatefulWidget<_TextScaleFactorReports> {
  final List<String> _events = [];

  @override
  void reportTextScaleFactor(double? textScaleFactor) =>
      setState(() => _events.add('$textScaleFactor'));

  @override
  Widget build(BuildContext context) => _EventLog(events: _events);
}

/// The most recent [events], newest first, numbered in order of arrival.
class _EventLog extends StatelessWidget {
  const _EventLog({required this.events});

  static const int _maxVisible = 12;

  final List<String> events;

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) return const Text('No events yet');

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, event) in events.indexed.toList().reversed.take(
          _maxVisible,
        ))
          _ResultTile(label: '#${index + 1}', value: event),
      ],
    );
  }
}

/// A label and its value on one row.
class _ResultTile extends StatelessWidget {
  const _ResultTile({required this.label, required this.value});

  final String label;

  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        spacing: 16,
        children: [
          Text(label, style: textTheme.labelLarge),
          Expanded(
            child: Text(
              value,
              style: textTheme.bodyMedium,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

extension on Size {
  String toDisplay() =>
      '${width.toStringAsFixed(0)} x ${height.toStringAsFixed(0)}';
}
