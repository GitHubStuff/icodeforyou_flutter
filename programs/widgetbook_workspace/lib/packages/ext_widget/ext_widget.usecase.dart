// programs/widgetbook_workspace/lib/packages/ext_widget/ext_widget.usecase.dart
import 'package:ext_widget/ext_widget.dart' show ExtWidget;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' show UseCase;

/// Hides a counter while its space stays in the layout. The count survives
/// the toggle.
@UseCase(name: 'hide', type: ExtWidgetShowcase)
Widget hideUseCase(BuildContext context) {
  final shouldHide = context.knobs.boolean(label: 'shouldHide');

  return ExtWidgetShowcase(
    children: [
      const _Tile(label: 'Above'),
      const _Counter().hide(shouldHide),
      const _Tile(label: 'Below'),
    ],
  );
}

/// Collapses a counter at once, so the tile below moves up. The count
/// survives the toggle.
@UseCase(name: 'remove', type: ExtWidgetShowcase)
Widget removeUseCase(BuildContext context) {
  final shouldRemove = context.knobs.boolean(label: 'shouldRemove');

  return ExtWidgetShowcase(
    children: [
      const _Tile(label: 'Above'),
      const _Counter().remove(shouldRemove),
      const _Tile(label: 'Below'),
    ],
  );
}

/// Collapses a counter with the gap closing over a chosen duration. The
/// counter disappears at once; only the gap animates.
@UseCase(name: 'removeAnimated', type: ExtWidgetShowcase)
Widget removeAnimatedUseCase(BuildContext context) {
  final shouldRemove = context.knobs.boolean(label: 'shouldRemove');
  final milliseconds = context.knobs.int.slider(
    label: 'Duration (ms)',
    initialValue: 300,
    max: 2000,
  );
  final curve = context.knobs.object.dropdown<_CurveOption>(
    label: 'Curve',
    options: _CurveOption.values,
    initialOption: _CurveOption.easeInOut,
    labelBuilder: (option) => option.name,
  );
  final alignment = _alignmentKnob(
    context,
    initialOption: _AlignmentOption.topCenter,
  );
  final clipBehavior = context.knobs.object.dropdown<Clip>(
    label: 'Clip behavior',
    options: Clip.values,
    initialOption: Clip.hardEdge,
    labelBuilder: (clip) => clip.name,
  );

  return ExtWidgetShowcase(
    children: [
      const _Tile(label: 'Above'),
      const _Counter().removeAnimated(
        shouldRemove,
        duration: Duration(milliseconds: milliseconds),
        curve: curve.curve,
        alignment: alignment,
        clipBehavior: clipBehavior,
      ),
      const _Tile(label: 'Below'),
    ],
  );
}

/// Fits a wide, a tall and a small widget into the same square. Each keeps
/// its aspect ratio, and the small one is scaled up.
@UseCase(name: 'squareFit', type: ExtWidgetShowcase)
Widget squareFitUseCase(BuildContext context) {
  final side = context.knobs.int.slider(
    label: 'side',
    initialValue: 120,
    min: 40,
    max: 240,
  );
  final alignment = _alignmentKnob(
    context,
    initialOption: _AlignmentOption.center,
  );
  final outline = Theme.of(context).colorScheme.outline;

  return ExtWidgetShowcase(
    children: [
      for (final (caption, tile) in const [
        ('Wide, 200 by 100', _Tile(label: 'Wide', width: 200, height: 100)),
        ('Tall, 100 by 200', _Tile(label: 'Tall', width: 100, height: 200)),
        ('Small, 48 by 24', _Tile(label: 'Small', width: 48, height: 24)),
      ])
        _Captioned(
          caption: caption,
          child: tile
              .squareFit(side: side.toDouble(), alignment: alignment)
              .withBorder(outline),
        ),
    ],
  );
}

/// Paints a color behind text without changing its size.
@UseCase(name: 'withBackground', type: ExtWidgetShowcase)
Widget withBackgroundUseCase(BuildContext context) {
  final color = context.knobs.color(
    label: 'color',
    initialValue: Colors.amber,
  );

  return ExtWidgetShowcase(
    children: [
      _Captioned(
        caption: 'Without',
        child: Text('Hello', style: _sampleStyle(context)),
      ),
      _Captioned(
        caption: 'withBackground()',
        child: Text(
          'Hello',
          style: _sampleStyle(context),
        ).withBackground(color),
      ),
    ],
  );
}

/// Draws a border over the edge of an opaque tile. The tile keeps its size
/// and is not clipped, so with a radius its square corners show outside the
/// curve.
@UseCase(name: 'withBorder', type: ExtWidgetShowcase)
Widget withBorderUseCase(BuildContext context) {
  final color = context.knobs.color(
    label: 'color',
    initialValue: Colors.deepOrange,
  );
  final width = context.knobs.int.slider(
    label: 'width',
    initialValue: 4,
    max: 24,
  );
  final radius = context.knobs.int.slider(
    label: 'radius',
    initialValue: 12,
    max: 40,
  );
  final style = context.knobs.object.dropdown<BorderStyle>(
    label: 'style',
    options: BorderStyle.values,
    initialOption: BorderStyle.solid,
    labelBuilder: (style) => style.name,
  );

  return ExtWidgetShowcase(
    children: [
      _Captioned(
        caption: 'Defaults: 1.5 wide, square corners',
        child: const _Tile(label: 'Default').withBorder(color),
      ),
      _Captioned(
        caption: 'From the knobs, over an opaque tile',
        child: const _Tile(label: 'Opaque').withBorder(
          color,
          width: width.toDouble(),
          radius: radius.toDouble(),
          style: style,
        ),
      ),
      _Captioned(
        caption: 'From the knobs, over padded text',
        child: Text('Hello', style: _sampleStyle(context))
            .withPaddingAll(24)
            .withBorder(
              color,
              width: width.toDouble(),
              radius: radius.toDouble(),
              style: style,
            ),
      ),
    ],
  );
}

/// Renders a tile at a chosen opacity, above fixed steps from 0.0 to 1.0.
@UseCase(name: 'withOpacity', type: ExtWidgetShowcase)
Widget withOpacityUseCase(BuildContext context) {
  final percent = context.knobs.int.slider(
    label: 'Opacity percent',
    initialValue: 50,
    max: 100,
  );
  final opacity = percent / 100;

  return ExtWidgetShowcase(
    children: [
      _Captioned(
        caption: 'withOpacity($opacity)',
        child: const _Tile(label: 'Chosen').withOpacity(opacity),
      ),
      for (final step in const [0.0, 0.25, 0.5, 0.75, 1.0])
        _Captioned(
          caption: 'withOpacity($step)',
          child: _Tile(label: '$step').withOpacity(step),
        ),
    ],
  );
}

/// Pads each side separately. The shaded area is the padded result.
@UseCase(name: 'withPadding', type: ExtWidgetShowcase)
Widget withPaddingUseCase(BuildContext context) {
  final left = _insetKnob(context, 'left', initialValue: 32);
  final right = _insetKnob(context, 'right');
  final top = _insetKnob(context, 'top', initialValue: 16);
  final bottom = _insetKnob(context, 'bottom');

  return ExtWidgetShowcase(
    children: [
      const _Tile(label: 'Widget')
          .withPadding(left: left, right: right, top: top, bottom: bottom)
          .withBackground(_shade(context)),
    ],
  );
}

/// Pads all four sides equally. The shaded area is the padded result.
@UseCase(name: 'withPaddingAll', type: ExtWidgetShowcase)
Widget withPaddingAllUseCase(BuildContext context) {
  final value = _insetKnob(context, 'value', initialValue: 16);

  return ExtWidgetShowcase(
    children: [
      const _Tile(label: 'Widget')
          .withPaddingAll(value)
          .withBackground(_shade(context)),
    ],
  );
}

/// Pads the horizontal and vertical sides in pairs. The shaded area is the
/// padded result.
@UseCase(name: 'withSymmetricPadding', type: ExtWidgetShowcase)
Widget withSymmetricPaddingUseCase(BuildContext context) {
  final horizontal = _insetKnob(context, 'horizontal', initialValue: 32);
  final vertical = _insetKnob(context, 'vertical', initialValue: 8);

  return ExtWidgetShowcase(
    children: [
      const _Tile(label: 'Widget')
          .withSymmetricPadding(horizontal: horizontal, vertical: vertical)
          .withBackground(_shade(context)),
    ],
  );
}

/// Pads each side separately and fills the padded area with a color.
@UseCase(name: 'withWrap', type: ExtWidgetShowcase)
Widget withWrapUseCase(BuildContext context) {
  final left = _insetKnob(context, 'left', initialValue: 32);
  final right = _insetKnob(context, 'right', initialValue: 32);
  final top = _insetKnob(context, 'top', initialValue: 8);
  final bottom = _insetKnob(context, 'bottom', initialValue: 8);
  final color = context.knobs.color(
    label: 'color',
    initialValue: Colors.amber,
  );

  return ExtWidgetShowcase(
    children: [
      const _Tile(label: 'Widget').withWrap(
        left: left,
        right: right,
        top: top,
        bottom: bottom,
        color: color,
      ),
    ],
  );
}

/// Pads all four sides equally and fills the padded area with a color.
@UseCase(name: 'withWrapAll', type: ExtWidgetShowcase)
Widget withWrapAllUseCase(BuildContext context) {
  final value = _insetKnob(context, 'value', initialValue: 16);
  final color = context.knobs.color(
    label: 'color',
    initialValue: Colors.amber,
  );

  return ExtWidgetShowcase(
    children: [
      const _Tile(label: 'Widget').withWrapAll(value, color: color),
    ],
  );
}

/// Shows that order matters when members are chained: each one wraps the
/// result of the one before it.
@UseCase(name: 'chaining', type: ExtWidgetShowcase)
Widget chainingUseCase(BuildContext context) {
  final colorScheme = Theme.of(context).colorScheme;
  const tile = _Tile(label: 'Widget');

  return ExtWidgetShowcase(
    children: [
      _Captioned(
        caption: 'Padding, then border: the border is outside',
        child: tile.withPaddingAll(16).withBorder(colorScheme.error, width: 4),
      ),
      _Captioned(
        caption: 'Border, then padding: the border hugs the tile',
        child: tile.withBorder(colorScheme.error, width: 4).withPaddingAll(16),
      ),
      _Captioned(
        caption: 'Padding, background, border, then opacity',
        child: tile
            .withPaddingAll(16)
            .withBackground(_shade(context))
            .withBorder(colorScheme.error, width: 4)
            .withOpacity(0.5),
      ),
    ],
  );
}

/// Anchor widget for the [ExtWidget] use cases. An extension is not a
/// [Type], so it cannot be the `type` of a use case itself.
class ExtWidgetShowcase extends StatelessWidget {
  /// Creates a showcase that stacks [children] vertically, with no gap
  /// between them, so a removed child leaves nothing behind.
  const ExtWidgetShowcase({required this.children, super.key});

  /// The samples to display, each at its own size.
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
              mainAxisSize: MainAxisSize.min,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

/// Slider for one padding inset, in logical pixels.
double _insetKnob(
  BuildContext context,
  String label, {
  int initialValue = 0,
}) => context.knobs.int
    .slider(label: label, initialValue: initialValue, max: 64)
    .toDouble();

/// Dropdown over the common alignments.
Alignment _alignmentKnob(
  BuildContext context, {
  required _AlignmentOption initialOption,
}) => context.knobs.object
    .dropdown<_AlignmentOption>(
      label: 'Alignment',
      options: _AlignmentOption.values,
      initialOption: initialOption,
      labelBuilder: (option) => option.name,
    )
    .alignment;

/// Fill that makes a padded area visible.
Color _shade(BuildContext context) =>
    Theme.of(context).colorScheme.surfaceContainerHighest;

/// Style for the text samples.
TextStyle? _sampleStyle(BuildContext context) =>
    Theme.of(context).textTheme.headlineMedium;

/// Alignments offered by the alignment knob.
enum _AlignmentOption {
  topLeft(Alignment.topLeft),
  topCenter(Alignment.topCenter),
  topRight(Alignment.topRight),
  centerLeft(Alignment.centerLeft),
  center(Alignment.center),
  centerRight(Alignment.centerRight),
  bottomLeft(Alignment.bottomLeft),
  bottomCenter(Alignment.bottomCenter),
  bottomRight(Alignment.bottomRight);

  const _AlignmentOption(this.alignment);

  final Alignment alignment;
}

/// Curves offered by the removeAnimated use case.
enum _CurveOption {
  linear(Curves.linear),
  easeIn(Curves.easeIn),
  easeOut(Curves.easeOut),
  easeInOut(Curves.easeInOut),
  bounceOut(Curves.bounceOut);

  const _CurveOption(this.curve);

  final Curve curve;
}

/// Places [caption] above [child], with a gap around the pair.
final class _Captioned extends StatelessWidget {
  const _Captioned({required this.caption, required this.child});

  final String caption;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Text(
            caption,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          child,
        ],
      ),
    );
  }
}

/// An opaque box of a fixed size with a centered [label].
final class _Tile extends StatelessWidget {
  const _Tile({required this.label, this.width = 120, this.height = 56});

  final String label;

  final double width;

  final double height;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colorScheme.primaryContainer,
      child: SizedBox(
        width: width,
        height: height,
        child: Center(
          child: Text(
            label,
            style: TextStyle(color: colorScheme.onPrimaryContainer),
          ),
        ),
      ),
    );
  }
}

/// A button that counts its own taps, so a toggle that lost its state would
/// reset it to zero.
final class _Counter extends StatefulWidget {
  const _Counter();

  @override
  State<_Counter> createState() => _CounterState();
}

final class _CounterState extends State<_Counter> {
  static const EdgeInsets _gap = EdgeInsets.symmetric(vertical: 8);

  int _count = 0;

  void _increment() => setState(() => _count++);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: _gap,
      child: FilledButton(
        onPressed: _increment,
        child: Text('Tapped $_count times'),
      ),
    );
  }
}
