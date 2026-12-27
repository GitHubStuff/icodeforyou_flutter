// programs/widgetbook_workspace/lib/packages/ext_color/color_pair.usecase.dart
import 'package:ext_color/ext_color.dart' show ColorExt, ColorPair;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// Named pairs offered by the preset gallery.
const List<(String, ColorPair)> _presets = [
  (
    'Surface',
    ColorPair(dark: Color(0xFF121212), light: Color(0xFFFAFAFA)),
  ),
  (
    'Accent',
    ColorPair(dark: Color(0xFF80CBC4), light: Color(0xFF00695C)),
  ),
  (
    'Warning',
    ColorPair(dark: Color(0xFFFFCC80), light: Color(0xFFE65100)),
  ),
  (
    'Error',
    ColorPair(dark: Color(0xFFEF9A9A), light: Color(0xFFC62828)),
  ),
];

/// Interactive [ColorPair] resolved under a theme of the chosen brightness.
@widgetbook.UseCase(name: 'Interactive', type: ColorPair)
Widget buildColorPairInteractive(BuildContext context) {
  final brightness = context.knobs.object.dropdown<Brightness>(
    label: 'Theme brightness',
    options: Brightness.values,
    initialOption: Theme.of(context).brightness,
    labelBuilder: (brightness) => brightness.name,
  );
  final dark = context.knobs.color(
    label: 'Dark color',
    initialValue: const Color(0xFF80CBC4),
  );
  final light = context.knobs.color(
    label: 'Light color',
    initialValue: const Color(0xFF00695C),
  );

  return _Stage(
    children: [
      _Themed(
        brightness: brightness,
        child: _PairPanel(
          pair: ColorPair(dark: dark, light: light),
        ),
      ),
    ],
  );
}

/// One pair resolved under both brightnesses at once.
@widgetbook.UseCase(name: 'Both Themes', type: ColorPair)
Widget buildColorPairBothThemes(BuildContext context) {
  const pair = ColorPair(dark: Color(0xFF80CBC4), light: Color(0xFF00695C));

  return _Stage(
    children: [
      for (final brightness in Brightness.values)
        _Themed(
          brightness: brightness,
          child: const _PairPanel(pair: pair),
        ),
    ],
  );
}

/// Every preset pair under both brightnesses.
@widgetbook.UseCase(name: 'Preset Gallery', type: ColorPair)
Widget buildColorPairPresetGallery(BuildContext context) {
  return _Stage(
    children: [
      for (final brightness in Brightness.values)
        _Themed(
          brightness: brightness,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              for (final (name, pair) in _presets)
                _CurrentColor(label: name, pair: pair),
            ],
          ),
        ),
    ],
  );
}

/// Backdrop that supplies the `Material` ancestor, a bounded width, and
/// scrolling.
final class _Stage extends StatelessWidget {
  const _Stage({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: 16,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

/// Places [child] under a theme of the given [brightness], on that theme's
/// surface.
final class _Themed extends StatelessWidget {
  const _Themed({required this.brightness, required this.child});

  final Brightness brightness;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(brightness: brightness),
      child: Card.outlined(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    );
  }
}

/// Reports everything [pair] resolves to under the ambient theme.
final class _PairPanel extends StatelessWidget {
  const _PairPanel({required this.pair});

  final ColorPair pair;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        _CurrentColor(label: 'current()', pair: pair),
        Text('isDark(): ${pair.isDark(context)}'),
        Text('isLight(): ${pair.isLight(context)}'),
      ],
    );
  }
}

/// Fills a bar with the color [pair] resolves to under the ambient theme.
final class _CurrentColor extends StatelessWidget {
  const _CurrentColor({required this.label, required this.pair});

  final String label;

  final ColorPair pair;

  @override
  Widget build(BuildContext context) {
    final color = pair.current(context);
    return ColoredBox(
      color: color,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          label,
          style: TextStyle(color: color.contrastingColor()),
        ),
      ),
    );
  }
}
