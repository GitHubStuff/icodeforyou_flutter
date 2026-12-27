// programs/widgetbook_workspace/lib/packages/animated_checkbox/animated_checkbox.usecase.dart
import 'package:animated_checkbox/animated_checkbox.dart' show AnimatedCheckbox;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

typedef _NamedCurve = ({String label, Curve curve});

const List<_NamedCurve> _curves = [
  (label: 'easeInOutQuart', curve: Curves.easeInOutQuart),
  (label: 'linear', curve: Curves.linear),
  (label: 'easeIn', curve: Curves.easeIn),
  (label: 'easeOut', curve: Curves.easeOut),
];

/// Interactive [AnimatedCheckbox] with knobs for its size, colours,
/// duration and curve; tap it to toggle `draw`.
@widgetbook.UseCase(name: 'Interactive', type: AnimatedCheckbox)
Widget buildAnimatedCheckboxInteractive(BuildContext context) {
  final width = context.knobs.double.slider(
    label: 'Width',
    initialValue: 100,
    min: 5,
    max: 240,
  );
  final milliseconds = context.knobs.int.slider(
    label: 'Duration (ms)',
    initialValue: 850,
    min: 100,
    max: 3000,
  );
  final curve = context.knobs.object.dropdown<_NamedCurve>(
    label: 'Curve',
    options: _curves,
    initialOption: _curves.first,
    labelBuilder: (option) => option.label,
  );
  final strokeColor = context.knobs.color(
    label: 'Stroke color',
    initialValue: Colors.purple,
  );
  final background = context.knobs.color(
    label: 'Background',
    initialValue: Colors.transparent,
  );

  return _Stage(
    child: _TapToToggle(
      builder: (draw, onAnimationComplete) => AnimatedCheckbox(
        draw: draw,
        onAnimationComplete: onAnimationComplete,
        width: width,
        duration: Duration(milliseconds: milliseconds),
        curve: curve.curve,
        strokeColor: strokeColor,
        background: background,
      ),
    ),
  );
}

/// Draws and dissolves without end, each completion starting the other.
@widgetbook.UseCase(name: 'Loop', type: AnimatedCheckbox)
Widget buildAnimatedCheckboxLoop(BuildContext context) {
  return const _Stage(child: _Loop());
}

/// The same toggle under different curves; tap to run them together.
@widgetbook.UseCase(name: 'Curve Gallery', type: AnimatedCheckbox)
Widget buildAnimatedCheckboxCurveGallery(BuildContext context) {
  return _Stage(
    child: _TapToToggle(
      builder: (draw, onAnimationComplete) => _Gallery(
        children: [
          for (final (:label, :curve) in _curves)
            _Captioned(
              caption: label,
              child: AnimatedCheckbox(
                draw: draw,
                onAnimationComplete: onAnimationComplete,
                curve: curve,
              ),
            ),
        ],
      ),
    ),
  );
}

/// Checkmarks shaped by their start, mid and finish offsets.
@widgetbook.UseCase(name: 'Shape Gallery', type: AnimatedCheckbox)
Widget buildAnimatedCheckboxShapeGallery(BuildContext context) {
  const shapes = [
    (
      caption: 'Default',
      start: Offset(0.05, 0.52),
      mid: Offset(0.45, 0.95),
      finish: Offset(0.95, 0.06),
    ),
    (
      caption: 'Inset',
      start: Offset(0.25, 0.52),
      mid: Offset(0.45, 0.72),
      finish: Offset(0.75, 0.3),
    ),
    (
      caption: 'Shallow',
      start: Offset(0.05, 0.5),
      mid: Offset(0.35, 0.7),
      finish: Offset(0.95, 0.3),
    ),
  ];

  return _Stage(
    child: _TapToToggle(
      builder: (draw, onAnimationComplete) => _Gallery(
        children: [
          for (final (:caption, :start, :mid, :finish) in shapes)
            _Captioned(
              caption: caption,
              child: AnimatedCheckbox(
                draw: draw,
                onAnimationComplete: onAnimationComplete,
                startOffset: start,
                midOffset: mid,
                finishOffset: finish,
              ),
            ),
        ],
      ),
    ),
  );
}

/// [AnimatedCheckbox] from list-row size upwards.
@widgetbook.UseCase(name: 'Size Gallery', type: AnimatedCheckbox)
Widget buildAnimatedCheckboxSizeGallery(BuildContext context) {
  return _Stage(
    child: _TapToToggle(
      builder: (draw, onAnimationComplete) => _Gallery(
        children: [
          for (final width in const <double>[24, 48, 100, 160])
            _Captioned(
              caption: '${width.toInt()}',
              child: AnimatedCheckbox(
                draw: draw,
                onAnimationComplete: onAnimationComplete,
                width: width,
              ),
            ),
        ],
      ),
    ),
  );
}

/// Backdrop that centers [child] and scrolls it when space is short.
final class _Stage extends StatelessWidget {
  const _Stage({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: child,
        ),
      ),
    );
  }
}


/// Flips `draw` on each tap and shows the last completion reported.
///
/// [AnimatedCheckbox] has no tap handling of its own.
final class _TapToToggle extends StatefulWidget {
  const _TapToToggle({required this.builder});

  final Widget Function(bool, ValueChanged<bool>) builder;

  @override
  State<_TapToToggle> createState() => _TapToToggleState();
}

final class _TapToToggleState extends State<_TapToToggle> {
  bool _draw = true;
  bool? _completed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _toggle,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 24,
        children: [
          widget.builder(_draw, _report),
          Text(
            'Tap to toggle. onAnimationComplete: ${_completed ?? '-'}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  void _toggle() => setState(() => _draw = !_draw);

  void _report(bool draw) => setState(() => _completed = draw);
}

final class _Loop extends StatefulWidget {
  const _Loop();

  @override
  State<_Loop> createState() => _LoopState();
}

final class _LoopState extends State<_Loop> {
  bool _draw = true;

  @override
  Widget build(BuildContext context) {
    return AnimatedCheckbox(
      draw: _draw,
      onAnimationComplete: (draw) => setState(() => _draw = !draw),
    );
  }
}

final class _Gallery extends StatelessWidget {
  const _Gallery({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: 32,
      runSpacing: 32,
      children: children,
    );
  }
}

/// [child] above a [caption].
final class _Captioned extends StatelessWidget {
  const _Captioned({required this.caption, required this.child});

  final String caption;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        child,
        Text(caption, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
