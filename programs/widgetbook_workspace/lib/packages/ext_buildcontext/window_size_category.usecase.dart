// programs/widgetbook_workspace/lib/packages/ext_buildcontext/window_size_category.usecase.dart
import 'package:ext_buildcontext/ext_buildcontext.dart' show WindowSizeCategory;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// Widths on each side of every breakpoint, for the gallery.
const List<double> _edgeWidths = [
  0,
  599,
  600,
  839,
  840,
  1199,
  1200,
  1599,
  1600,
  double.infinity,
];

/// Interactive use case: a width knob resolved with `fromWidth`.
///
/// Every category is drawn narrowest first; the one the width resolves
/// to is highlighted, with its half-open range beneath.
@widgetbook.UseCase(name: 'Interactive', type: WindowSizeCategory)
Widget buildWindowSizeCategoryInteractive(BuildContext context) {
  final width = context.knobs.double.slider(
    label: 'Width (dp)',
    initialValue: 720,
    max: 2000,
    divisions: 200,
  );

  return _Stage(
    child: _Labelled(
      label: 'fromWidth(${_dp(width)})',
      child: _CategoryDemo(category: WindowSizeCategory.fromWidth(width)),
    ),
  );
}

/// Preset use case: `of(context)` for the window this use case is drawn
/// in. Resize the window, or change the Widgetbook viewport, and the
/// highlighted category follows.
@widgetbook.UseCase(name: 'Current Window', type: WindowSizeCategory)
Widget buildWindowSizeCategoryCurrentWindow(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;

  return _Stage(
    child: _Labelled(
      label: 'of(context)  ·  window width ${_dp(width)} dp',
      child: _CategoryDemo(category: WindowSizeCategory.of(context)),
    ),
  );
}

/// Gallery use case: `fromWidth` on each side of every breakpoint, plus
/// zero and infinity. Upper bounds are exclusive, so a width equal to a
/// breakpoint belongs to the wider category.
@widgetbook.UseCase(name: 'Breakpoint Gallery', type: WindowSizeCategory)
Widget buildWindowSizeCategoryBreakpointGallery(BuildContext context) {
  final textTheme = Theme.of(context).textTheme;

  return _Stage(
    child: Wrap(
      spacing: 48,
      runSpacing: 32,
      alignment: WrapAlignment.center,
      children: [
        for (final width in _edgeWidths)
          _Labelled(
            label: 'fromWidth(${_dp(width)})',
            child: Text(
              WindowSizeCategory.fromWidth(width).name,
              style: textTheme.headlineSmall,
            ),
          ),
      ],
    ),
  );
}

/// Formats a width in logical pixels without a fractional part.
String _dp(double width) => width.isInfinite ? '∞' : width.toStringAsFixed(0);

/// The half-open range of widths [category] covers, e.g. `[600, 840) dp`.
String _rangeOf(WindowSizeCategory category) {
  final lowerBound = category.index == 0
      ? 0.0
      : WindowSizeCategory.values[category.index - 1].upperBound;

  return '[${_dp(lowerBound)}, ${_dp(category.upperBound)}) dp';
}

/// Draws every [WindowSizeCategory] as a chip, highlights [category] and
/// shows its name and range.
class _CategoryDemo extends StatelessWidget {
  const _CategoryDemo({required this.category});

  final WindowSizeCategory category;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (final candidate in WindowSizeCategory.values)
              Chip(
                label: Text(candidate.name),
                backgroundColor: candidate == category
                    ? scheme.primaryContainer
                    : null,
                labelStyle: TextStyle(
                  color: candidate == category
                      ? scheme.onPrimaryContainer
                      : scheme.outline,
                ),
              ),
          ],
        ),
        Text(category.name, style: theme.textTheme.displaySmall),
        Text(_rangeOf(category), style: theme.textTheme.bodyLarge),
      ],
    );
  }
}

/// A gallery entry: [child] above a [label] naming what it shows.
class _Labelled extends StatelessWidget {
  const _Labelled({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        child,
        Text(label, style: Theme.of(context).textTheme.labelMedium),
      ],
    );
  }
}

/// Centred, padded, scrollable backdrop shared by every use case.
class _Stage extends StatelessWidget {
  const _Stage({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(48),
        child: child,
      ),
    );
  }
}
