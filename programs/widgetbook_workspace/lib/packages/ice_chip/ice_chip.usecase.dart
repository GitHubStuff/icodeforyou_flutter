// programs/widgetbook_workspace/lib/packages/ice_chip/ice_chip.usecase.dart

import 'package:ice_chip/ice_chip.dart' show IceChip;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const Color _paleBlue = Color(0xFFB3E5FC);
const Color _indigo = Color(0xFF3F51B5);

/// An [IceChip.text] with a knob for every parameter, and a press count.
@widgetbook.UseCase(name: 'Interactive', type: IceChip)
Widget buildIceChipInteractive(BuildContext context) {
  const defaultLabel = 'Vanilla';

  final label = context.knobs.string(
    label: 'Label',
    initialValue: defaultLabel,
    description: 'An empty label is not allowed; the default is used instead.',
  );
  final backgroundColor = context.knobs.color(
    label: 'Background color',
    initialValue: _paleBlue,
  );
  final showBorder = context.knobs.boolean(
    label: 'Show border',
    initialValue: true,
  );

  return _Stage(
    child: _PressCounter(
      builder: (onPress) => IceChip.text(
        label.isEmpty ? defaultLabel : label,
        backgroundColor: backgroundColor,
        showBorder: showBorder,
        onPress: onPress,
      ),
    ),
  );
}

/// Light and dark fills; the label switches between black and white.
@widgetbook.UseCase(name: 'Background colors', type: IceChip)
Widget buildIceChipBackgroundColors(BuildContext context) {
  const backgrounds = <String, Color>{
    'Vanilla': Color(0xFFFFF8E1),
    'Mint': Color(0xFFA5D6A7),
    'Sky': _paleBlue,
    'Cherry': Color(0xFFB71C1C),
    'Grape': Color(0xFF4A148C),
    'Liquorice': Color(0xFF212121),
  };

  return _Stage(
    child: _ChipWrap(
      children: [
        for (final MapEntry(key: label, value: color) in backgrounds.entries)
          IceChip.text(
            label,
            backgroundColor: color,
            showBorder: true,
            onPress: _ignorePress,
          ),
      ],
    ),
  );
}

/// The same chip with and without its border; both have the same size.
@widgetbook.UseCase(name: 'Border', type: IceChip)
Widget buildIceChipBorder(BuildContext context) {
  return _Stage(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        for (final showBorder in [true, false])
          IceChip.text(
            'Vanilla',
            backgroundColor: _paleBlue,
            showBorder: showBorder,
            onPress: _ignorePress,
          ),
      ],
    ),
  );
}

/// Widget content, which inherits a contrasting color unless it sets one.
@widgetbook.UseCase(name: 'Custom child', type: IceChip)
Widget buildIceChipCustomChild(BuildContext context) {
  const children = <Widget>[
    Icon(Icons.ac_unit),
    Text('Mixed case'),
    Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [Icon(Icons.icecream), Text('Icon and text')],
    ),
    Icon(Icons.favorite, color: Colors.red),
  ];

  return _Stage(
    child: _ChipWrap(
      children: [
        for (final backgroundColor in [_paleBlue, _indigo])
          for (final child in children)
            IceChip(
              child,
              backgroundColor: backgroundColor,
              showBorder: true,
              onPress: _ignorePress,
            ),
      ],
    ),
  );
}

/// The border follows the theme; the label follows the background.
@widgetbook.UseCase(name: 'Light and dark theme', type: IceChip)
Widget buildIceChipLightAndDarkTheme(BuildContext context) {
  return _Stage(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        for (final brightness in Brightness.values.reversed)
          _ThemedPanel(
            brightness: brightness,
            child: _ChipWrap(
              children: [
                IceChip.text(
                  'Pale fill',
                  backgroundColor: _paleBlue,
                  showBorder: true,
                  onPress: _ignorePress,
                ),
                IceChip.text(
                  'Deep fill',
                  backgroundColor: _indigo,
                  showBorder: true,
                  onPress: _ignorePress,
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

void _ignorePress() {}

/// Backdrop that supplies the `Material` ancestor and a bounded width.
class _Stage extends StatelessWidget {
  const _Stage({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Lays chips out in centered rows.
class _ChipWrap extends StatelessWidget {
  const _ChipWrap({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: children,
    );
  }
}

/// Shows [child] on a surface with its own theme [brightness].
class _ThemedPanel extends StatelessWidget {
  const _ThemedPanel({required this.brightness, required this.child});

  final Brightness brightness;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(brightness: brightness),
      child: Material(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: child,
        ),
      ),
    );
  }
}

/// Counts the presses of the chip that [builder] returns.
class _PressCounter extends StatefulWidget {
  const _PressCounter({required this.builder});

  final Widget Function(VoidCallback onPress) builder;

  @override
  State<_PressCounter> createState() => _PressCounterState();
}

class _PressCounterState extends State<_PressCounter> {
  int _presses = 0;

  void _onPress() => setState(() => _presses++);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        widget.builder(_onPress),
        Text('Presses: $_presses'),
      ],
    );
  }
}
