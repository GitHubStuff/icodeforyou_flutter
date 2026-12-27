// programs/widgetbook_workspace/lib/packages/orientation_flex/aspect_shape.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:orientation_flex/orientation_flex.dart' show AspectShape;
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' show UseCase;

/// Classifies a size chosen with knobs.
@UseCase(name: 'Interactive', type: AspectShapeShowcase)
Widget interactiveUseCase(BuildContext context) {
  final size = Size(
    context.knobs.double.slider(
      label: 'Width',
      initialValue: 200,
      max: 300,
      divisions: 60,
      precision: 0,
    ),
    context.knobs.double.slider(
      label: 'Height',
      initialValue: 150,
      max: 300,
      divisions: 60,
      precision: 0,
    ),
  );
  final squareTolerance = context.knobs.double.slider(
    label: 'Square tolerance',
    max: 0.5,
    divisions: 50,
    precision: 2,
  );

  return AspectShapeShowcase(
    title: 'AspectShape.fromSize',
    hint: 'A size with a zero side counts as square.',
    children: [
      _ShapeTile(size: size, squareTolerance: squareTolerance),
      Center(
        child: SizedBox.fromSize(
          size: size,
          child: ColoredBox(color: Theme.of(context).colorScheme.primary),
        ),
      ),
    ],
  );
}

/// One size for each shape, and one that has no area.
@UseCase(name: 'fromSize', type: AspectShapeShowcase)
Widget fromSizeUseCase(BuildContext context) {
  return AspectShapeShowcase(
    title: 'fromSize',
    hint: 'With the default tolerance only an exact 1:1 size is square.',
    children: [
      for (final size in const [
        Size(800, 600),
        Size(600, 800),
        Size(600, 600),
        Size(1000, 997),
        Size(0, 600),
      ])
        _ShapeTile(size: size),
    ],
  );
}

/// The same size under a growing tolerance.
@UseCase(name: 'squareTolerance', type: AspectShapeShowcase)
Widget squareToleranceUseCase(BuildContext context) {
  return AspectShapeShowcase(
    title: 'squareTolerance',
    hint:
        'The long side is 25% longer, so a tolerance of 0.25 or more makes '
        'it square.',
    children: [
      for (final tolerance in const [0.0, 0.1, 0.25, 0.5])
        _ShapeTile(
          size: const Size(1250, 1000),
          squareTolerance: tolerance,
        ),
    ],
  );
}

/// Anchor widget for the [AspectShape] use cases.
///
/// [AspectShape] is an enum, not a [Widget], so Widgetbook lists its use
/// cases under this showcase instead.
class AspectShapeShowcase extends StatelessWidget {
  /// Creates a showcase that presents [children] below [title] and [hint].
  const AspectShapeShowcase({
    required this.title,
    required this.hint,
    required this.children,
    super.key,
  });

  /// The name of the member on display.
  final String title;

  /// What the use case shows.
  final String hint;

  /// The results to show.
  final List<Widget> children;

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
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A size and tolerance, and the shape that they resolve to.
class _ShapeTile extends StatelessWidget {
  const _ShapeTile({
    required this.size,
    this.squareTolerance = AspectShape.defaultSquareTolerance,
  });

  final Size size;

  final double squareTolerance;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final shape = AspectShape.fromSize(size, squareTolerance: squareTolerance);
    final width = size.width.toStringAsFixed(0);
    final height = size.height.toStringAsFixed(0);
    final tolerance = squareTolerance.toStringAsFixed(2);

    return Row(
      spacing: 16,
      children: [
        Expanded(
          child: Text(
            '$width x $height, tolerance $tolerance',
            style: textTheme.labelLarge,
          ),
        ),
        Text(shape.name, style: textTheme.bodyMedium),
      ],
    );
  }
}
