// programs/widgetbook_workspace/lib/packages/uniform_cluster/button_pair.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:uniform_cluster/uniform_cluster.dart' show ButtonPair;
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// [ButtonPair] with knobs for its labels, its axis and each button's state.
@widgetbook.UseCase(name: 'Interactive', type: ButtonPair)
Widget buildButtonPairInteractive(BuildContext context) {
  final primaryText = context.knobs.string(
    label: 'Primary text',
    initialValue: 'Save',
  );
  final secondaryText = context.knobs.string(
    label: 'Secondary text',
    initialValue: 'Cancel',
  );
  final axis = context.knobs.object.segmented<Axis>(
    label: 'Axis',
    options: Axis.values,
    initialOption: Axis.horizontal,
    labelBuilder: (axis) => axis.name,
  );
  final isPrimaryEnabled = context.knobs.boolean(
    label: 'Primary enabled',
    initialValue: true,
  );
  final isSecondaryEnabled = context.knobs.boolean(
    label: 'Secondary enabled',
    initialValue: true,
  );

  return _Stage(
    child: _PressReport(
      builder: (report) => ButtonPair(
        axis: axis,
        primaryText: primaryText,
        secondaryText: secondaryText,
        onPrimary: isPrimaryEnabled ? () => report('onPrimary') : null,
        onSecondary: isSecondaryEnabled ? () => report('onSecondary') : null,
      ),
    ),
  );
}

/// [ButtonPair] along each [Axis], with its default labels.
@widgetbook.UseCase(name: 'Axis Gallery', type: ButtonPair)
Widget buildButtonPairAxisGallery(BuildContext context) => _Stage(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 32,
    children: [
      for (final axis in Axis.values)
        ButtonPair(axis: axis, onPrimary: () {}, onSecondary: () {}),
    ],
  ),
);

/// Shows the name of the callback that was called last.
class _PressReport extends StatefulWidget {
  const new({required this.builder});

  /// Builds the buttons, given the function that reports a press.
  final Widget Function(ValueChanged<String> report) builder;

  @override
  State<_PressReport> createState() => _PressReportState();
}

class _PressReportState extends State<_PressReport> {
  String _lastPress = 'nothing pressed yet';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      widget.builder((name) => setState(() => _lastPress = name)),
      Text('Last: $_lastPress'),
    ],
  );
}

/// Backdrop that supplies the [Material] ancestor and a bounded width.
class _Stage extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: child,
        ),
      ),
    ),
  );
}
