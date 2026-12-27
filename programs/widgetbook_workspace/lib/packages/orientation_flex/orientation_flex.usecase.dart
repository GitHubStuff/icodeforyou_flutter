// programs/widgetbook_workspace/lib/packages/orientation_flex/orientation_flex.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:orientation_flex/orientation_flex.dart'
    show AspectShape, OrientationFlex;
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const Size _portrait = Size(400, 600);
const Size _landscape = Size(600, 400);
const Size _square = Size(400, 400);
const Size _nearSquare = Size(420, 400);

/// A simulated viewport with knobs for its size and for the flex.
@widgetbook.UseCase(name: 'Interactive', type: OrientationFlex)
Widget buildOrientationFlexInteractive(BuildContext context) {
  final viewport = Size(
    _extentKnob(context, label: 'Viewport width', initialValue: 600),
    _extentKnob(context, label: 'Viewport height', initialValue: 400),
  );
  final squareTolerance = context.knobs.double.slider(
    label: 'Square tolerance',
    max: 0.5,
    divisions: 50,
    precision: 2,
  );

  return _Stage(
    children: [
      _Viewport(
        size: viewport,
        squareTolerance: squareTolerance,
        child: OrientationFlex(
          squareTolerance: squareTolerance,
          forPortrait: _enumKnob(
            context,
            label: 'For portrait',
            options: Axis.values,
            initialOption: Axis.vertical,
          ),
          forLandscape: _enumKnob(
            context,
            label: 'For landscape',
            options: Axis.values,
            initialOption: Axis.horizontal,
          ),
          forSquare: _enumKnob(
            context,
            label: 'For square',
            options: Axis.values,
            initialOption: Axis.vertical,
          ),
          mainAxisAlignment: _enumKnob(
            context,
            label: 'Main axis alignment',
            options: MainAxisAlignment.values,
            initialOption: MainAxisAlignment.start,
          ),
          crossAxisAlignment: _enumKnob(
            context,
            label: 'Cross axis alignment',
            // Baseline needs text children and a textBaseline.
            options: [
              for (final alignment in CrossAxisAlignment.values)
                if (alignment != CrossAxisAlignment.baseline) alignment,
            ],
            initialOption: CrossAxisAlignment.center,
          ),
          spacing: context.knobs.double.slider(
            label: 'Spacing',
            initialValue: 8,
            max: 32,
          ),
          children: _swatches,
        ),
      ),
    ],
  );
}

/// The default direction for each shape of viewport.
@widgetbook.UseCase(name: 'Viewport shapes', type: OrientationFlex)
Widget buildOrientationFlexViewportShapes(BuildContext context) {
  return _Stage(
    children: [
      for (final size in const [_portrait, _landscape, _square])
        _Viewport(
          size: size,
          child: const OrientationFlex(spacing: 8, children: _swatches),
        ),
    ],
  );
}

/// The same viewport without and with a tolerance that makes it square.
@widgetbook.UseCase(name: 'Square tolerance', type: OrientationFlex)
Widget buildOrientationFlexSquareTolerance(BuildContext context) {
  return _Stage(
    children: [
      for (final tolerance in const [0.0, 0.1])
        _Viewport(
          size: _nearSquare,
          squareTolerance: tolerance,
          child: OrientationFlex(
            squareTolerance: tolerance,
            spacing: 8,
            children: _swatches,
          ),
        ),
    ],
  );
}

/// The directions swapped: a row in portrait and a column in landscape.
@widgetbook.UseCase(name: 'Swapped directions', type: OrientationFlex)
Widget buildOrientationFlexSwappedDirections(BuildContext context) {
  return _Stage(
    children: [
      for (final size in const [_portrait, _landscape])
        _Viewport(
          size: size,
          child: const OrientationFlex(
            forPortrait: Axis.horizontal,
            forLandscape: Axis.vertical,
            spacing: 8,
            children: _swatches,
          ),
        ),
    ],
  );
}

/// The real viewport: resize the window, rotate the device or choose a
/// Widgetbook viewport to change the direction.
@widgetbook.UseCase(name: 'Live viewport', type: OrientationFlex)
Widget buildOrientationFlexLiveViewport(BuildContext context) {
  return const Scaffold(
    body: SafeArea(
      child: OrientationFlex(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 8,
        children: _swatches,
      ),
    ),
  );
}

const List<Widget> _swatches = [
  _Swatch(color: Colors.red),
  _Swatch(color: Colors.green),
  _Swatch(color: Colors.blue),
];

double _extentKnob(
  BuildContext context, {
  required String label,
  required double initialValue,
}) {
  return context.knobs.double.slider(
    label: label,
    initialValue: initialValue,
    // The smallest extent that holds all swatches at the largest spacing.
    min: 300,
    max: 800,
    divisions: 50,
    precision: 0,
  );
}

T _enumKnob<T extends Enum>(
  BuildContext context, {
  required String label,
  required List<T> options,
  required T initialOption,
}) {
  return context.knobs.object.dropdown<T>(
    label: label,
    options: options,
    initialOption: initialOption,
    labelBuilder: (option) => option.name,
  );
}

/// Backdrop that supplies the `Material` ancestor and a bounded width.
class _Stage extends StatelessWidget {
  const _Stage({required this.children});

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
              spacing: 24,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

/// Makes [child] see a viewport of [size], and scales it down to fit.
class _Viewport extends StatelessWidget {
  const _Viewport({
    required this.size,
    required this.child,
    this.squareTolerance = AspectShape.defaultSquareTolerance,
  });

  final Size size;

  /// Used for the caption only; [child] has its own.
  final double squareTolerance;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final shape = AspectShape.fromSize(size, squareTolerance: squareTolerance);
    final width = size.width.toStringAsFixed(0);
    final height = size.height.toStringAsFixed(0);
    final tolerance = squareTolerance.toStringAsFixed(2);

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Text('$width x $height, tolerance $tolerance: ${shape.name}'),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(size: size),
            child: Container(
              width: size.width,
              height: size.height,
              decoration: BoxDecoration(
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),
              child: child,
            ),
          ),
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color});

  static const double _extent = 64;

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: _extent,
      child: ColoredBox(color: color),
    );
  }
}
