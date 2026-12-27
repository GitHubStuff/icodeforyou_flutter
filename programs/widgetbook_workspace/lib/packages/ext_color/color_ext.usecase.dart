// programs/widgetbook_workspace/lib/packages/ext_color/color_ext.usecase.dart
import 'package:ext_color/ext_color.dart' show ColorExt;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' show UseCase;

/// Compares two colors channel by channel.
///
/// The round trip row rebuilds the first color from its `toInt()` value. It
/// can differ from the original, because `toInt()` rounds each channel to
/// 8 bits and `equals()` compares the unrounded channels.
@UseCase(name: 'equals', type: ColorExtShowcase)
Widget equalsUseCase(BuildContext context) {
  final first = context.knobs.color(
    label: 'First color',
    initialValue: Colors.teal,
  );
  final second = context.knobs.color(
    label: 'Second color',
    initialValue: Colors.teal,
  );
  final translucent = first.withAlphaValue();

  return ColorExtShowcase(
    children: [
      _ColorTile(label: 'first', color: first),
      _ColorTile(label: 'second', color: second),
      _ResultTile(
        label: 'first.equals(second)',
        value: '${first.equals(second)}',
      ),
      _ResultTile(
        label: 'first at 0.25 alpha equals its toInt() round trip',
        value: '${translucent.equals(Color(translucent.toInt()))}',
      ),
    ],
  );
}

/// Picks readable text for a background, with optional overrides, then
/// shows the choice across the Material primaries.
@UseCase(name: 'contrastingColor', type: ColorExtShowcase)
Widget contrastingColorUseCase(BuildContext context) {
  final background = context.knobs.color(
    label: 'Background',
    initialValue: Colors.indigo,
  );
  final isOverridden = context.knobs.boolean(
    label: 'Use overrides',
    description: 'Off uses black on light and white on dark.',
  );
  final forDark = context.knobs.color(
    label: 'forDark',
    description: 'Used on a dark background when overrides are on.',
    initialValue: Colors.amber,
  );
  final forLight = context.knobs.color(
    label: 'forLight',
    description: 'Used on a light background when overrides are on.',
    initialValue: Colors.indigo,
  );
  final contrast = background.contrastingColor(
    forDark: isOverridden ? forDark : null,
    forLight: isOverridden ? forLight : null,
  );

  return ColorExtShowcase(
    children: [
      _SampleText(
        text: 'Sample text',
        background: background,
        foreground: contrast,
      ),
      _ColorTile(label: 'contrastingColor()', color: contrast),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final primary in Colors.primaries)
            _SampleText(
              text: 'Aa',
              background: primary,
              foreground: primary.contrastingColor(),
            ),
        ],
      ),
    ],
  );
}

/// Converts a color to its 32-bit ARGB integer.
@UseCase(name: 'toInt', type: ColorExtShowcase)
Widget toIntUseCase(BuildContext context) {
  final color = context.knobs.color(
    label: 'Color',
    initialValue: Colors.deepPurple,
  );

  return ColorExtShowcase(
    children: [
      _ColorTile(label: 'color', color: color),
      _ResultTile(label: 'toInt()', value: '${color.toInt()}'),
      _ResultTile(label: 'toInt() as hex', value: _hex(color)),
    ],
  );
}

/// Sets the opacity of a color. Each swatch sits on black and white halves
/// so its translucency is visible.
@UseCase(name: 'withAlphaValue', type: ColorExtShowcase)
Widget withAlphaValueUseCase(BuildContext context) {
  final color = context.knobs.color(
    label: 'Color',
    initialValue: Colors.pink,
  );
  final percent = context.knobs.int.slider(
    label: 'Alpha percent',
    initialValue: 50,
    max: 100,
  );
  final alpha = percent / 100;

  return ColorExtShowcase(
    children: [
      _ColorTile(label: 'color', color: color),
      _ColorTile(
        label: 'withAlphaValue(), default 0.25',
        color: color.withAlphaValue(),
      ),
      _ColorTile(
        label: 'withAlphaValue($alpha)',
        color: color.withAlphaValue(alpha),
      ),
    ],
  );
}

/// Turns a color into its neon accent, then shows every Material primary
/// above its accent. Grey has no hue, so it is returned unchanged.
@UseCase(name: 'toNeonAccent', type: ColorExtShowcase)
Widget toNeonAccentUseCase(BuildContext context) {
  final color = context.knobs.color(
    label: 'Color',
    initialValue: Colors.green,
  );

  return ColorExtShowcase(
    children: [
      _ColorTile(label: 'color', color: color),
      _ColorTile(label: 'toNeonAccent()', color: color.toNeonAccent()),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final source in [...Colors.primaries, Colors.grey])
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Swatch(color: source),
                _Swatch(color: source.toNeonAccent()),
              ],
            ),
        ],
      ),
    ],
  );
}

/// Derives the near-white core of a neon tube, shown as lit text whose glow
/// is the matching accent.
@UseCase(name: 'toNeonCore', type: ColorExtShowcase)
Widget toNeonCoreUseCase(BuildContext context) {
  final color = context.knobs.color(
    label: 'Color',
    initialValue: Colors.pink,
  );
  final percent = context.knobs.int.slider(
    label: 'Tint percent',
    description: '0 is white and 100 is the full accent.',
    initialValue: 45,
    max: 100,
  );
  final tint = percent / 100;
  final accent = color.toNeonAccent();
  final core = color.toNeonCore(tint: tint);

  return ColorExtShowcase(
    children: [
      _NeonSample(core: core, glow: accent),
      _ColorTile(label: 'toNeonAccent()', color: accent),
      _ColorTile(
        label: 'toNeonCore(), default 0.45',
        color: color.toNeonCore(),
      ),
      _ColorTile(label: 'toNeonCore(tint: $tint)', color: core),
    ],
  );
}

/// Anchor widget for the [ColorExt] use cases. An extension is not a
/// [Type], so it cannot be the `type` of a use case itself.
class ColorExtShowcase extends StatelessWidget {
  /// Creates a showcase that stacks [children] vertically.
  const ColorExtShowcase({required this.children, super.key});

  /// The samples and results to display.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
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

/// Formats [color] as an eight digit ARGB literal.
String _hex(Color color) {
  final digits = color.toInt().toRadixString(16).toUpperCase();
  return '0x${digits.padLeft(8, '0')}';
}

/// Shows a [label] beside the [value] it produced.
final class _ResultTile extends StatelessWidget {
  const _ResultTile({required this.label, required this.value});

  final String label;

  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      spacing: 16,
      children: [
        Expanded(child: Text(label, style: textTheme.bodyMedium)),
        SelectableText(value, style: textTheme.titleMedium),
      ],
    );
  }
}

/// A [_ResultTile] for a [color], led by its swatch.
final class _ColorTile extends StatelessWidget {
  const _ColorTile({required this.label, required this.color});

  final String label;

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 16,
      children: [
        _Swatch(color: color),
        Expanded(
          child: _ResultTile(label: label, value: _hex(color)),
        ),
      ],
    );
  }
}

/// Paints [color] over black and white halves, which show through when it
/// is translucent.
final class _Swatch extends StatelessWidget {
  const _Swatch({required this.color});

  static const double _edge = 48;

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: _edge,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.black, Colors.black, Colors.white, Colors.white],
            stops: [0, 0.5, 0.5, 1],
          ),
        ),
        child: ColoredBox(color: color),
      ),
    );
  }
}

/// Shows [text] in [foreground] on [background].
final class _SampleText extends StatelessWidget {
  const _SampleText({
    required this.text,
    required this.background,
    required this.foreground,
  });

  final String text;

  final Color background;

  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: background,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(color: foreground),
        ),
      ),
    );
  }
}

/// Lit text on black: [core] fills the glyphs and [glow] surrounds them.
final class _NeonSample extends StatelessWidget {
  const _NeonSample({required this.core, required this.glow});

  final Color core;

  final Color glow;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black,
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          'NEON',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: core,
            fontSize: 56,
            shadows: [
              for (final blurRadius in const [4.0, 12.0, 32.0])
                Shadow(color: glow, blurRadius: blurRadius),
            ],
          ),
        ),
      ),
    );
  }
}
