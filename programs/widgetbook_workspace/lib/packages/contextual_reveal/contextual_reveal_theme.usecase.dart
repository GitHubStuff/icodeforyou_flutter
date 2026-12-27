// programs/widgetbook_workspace/lib/packages/contextual_reveal/contextual_reveal_theme.usecase.dart
import 'package:contextual_reveal/contextual_reveal.dart'
    show ContextualReveal, ContextualRevealPresentation, ContextualRevealTheme;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// Every theme value on a knob, starting from the ambient defaults.
///
/// The barrier shows on the dialog, the surface on the popover and bottom
/// sheet, and the back button on the page.
@widgetbook.UseCase(name: 'Interactive', type: ContextualRevealTheme)
Widget buildContextualRevealThemeInteractive(BuildContext context) {
  final defaults = ContextualRevealTheme.of(context);
  final presentation = context.knobs.object
      .dropdown<ContextualRevealPresentation>(
        label: 'Double-tap presentation',
        options: ContextualRevealPresentation.values,
        initialOption: ContextualRevealPresentation.dialog,
        labelBuilder: (presentation) => presentation.name,
      );
  final barrierColor = context.knobs.color(
    label: 'Barrier color',
    initialValue: defaults.barrierColor,
  );
  final surfaceColor = context.knobs.color(
    label: 'Surface color',
    initialValue: defaults.surfaceColor,
  );
  final popoverGap = context.knobs.double.slider(
    label: 'Popover gap',
    initialValue: defaults.popoverGap,
    max: 48,
  );
  final fadeInDuration = _durationKnob(
    context,
    label: 'Fade in (ms)',
    initialValue: defaults.fadeInDuration,
  );
  final fadeOutDuration = _durationKnob(
    context,
    label: 'Fade out (ms)',
    initialValue: defaults.fadeOutDuration,
  );
  final tapDwellDuration = _durationKnob(
    context,
    label: 'Tap dwell (ms)',
    initialValue: defaults.tapDwellDuration,
  );
  final hasCustomBackButton = context.knobs.boolean(
    label: 'Custom page back button',
  );

  return _Stage(
    children: [
      _ThemedReveal(
        label: 'Tap, hold or double-tap',
        presentation: presentation,
        theme: ContextualRevealTheme(
          barrierColor: barrierColor,
          surfaceColor: surfaceColor,
          popoverGap: popoverGap,
          fadeInDuration: fadeInDuration,
          fadeOutDuration: fadeOutDuration,
          tapDwellDuration: tapDwellDuration,
          pageBackButton: hasCustomBackButton ? const CloseButton() : null,
        ),
      ),
    ],
  );
}

/// The two default themes, which differ only in their barrier; double-tap
/// each to compare them.
@widgetbook.UseCase(name: 'Defaults Gallery', type: ContextualRevealTheme)
Widget buildContextualRevealThemeDefaultsGallery(BuildContext context) {
  return const _Stage(
    children: [
      _ThemedReveal(label: 'Light', theme: ContextualRevealTheme.light()),
      _ThemedReveal(label: 'Dark', theme: ContextualRevealTheme.dark()),
    ],
  );
}

Duration _durationKnob(
  BuildContext context, {
  required String label,
  required Duration initialValue,
}) {
  final milliseconds = context.knobs.int.slider(
    label: label,
    initialValue: initialValue.inMilliseconds,
    max: 3000,
  );
  return Duration(milliseconds: milliseconds);
}

/// Backdrop with a [Navigator] of its own, centering its children.
///
/// Popovers and pages are built by the nearest [Navigator]. Hosting one here
/// keeps them below Widgetbook's addons, so they follow the selected theme.
final class _Stage extends StatelessWidget {
  const _Stage({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Navigator(
      pages: [
        MaterialPage<void>(
          child: Material(
            child: Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 24,
                runSpacing: 24,
                children: children,
              ),
            ),
          ),
        ),
      ],
      // The stage is the only page and is never removed.
      onDidRemovePage: (_) {},
    );
  }
}

/// A [ContextualReveal] below a [Theme] that registers [theme].
final class _ThemedReveal extends StatelessWidget {
  const _ThemedReveal({
    required this.label,
    required this.theme,
    this.presentation = ContextualRevealPresentation.dialog,
  });

  final String label;
  final ContextualRevealTheme theme;
  final ContextualRevealPresentation presentation;

  @override
  Widget build(BuildContext context) {
    final ambient = Theme.of(context);

    return Theme(
      data: ambient.copyWith(
        extensions: [...ambient.extensions.values, theme],
      ),
      child: ContextualReveal.shared(
        // No background of its own, so the theme's surface shows through.
        content: const Padding(
          padding: EdgeInsets.all(16),
          child: Text('Revealed content'),
        ),
        doubleTapPresentation: presentation,
        child: _Anchor(label),
      ),
    );
  }
}

/// The labelled box the gestures are detected on.
final class _Anchor extends StatelessWidget {
  const _Anchor(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          label,
          style: TextStyle(color: colors.onPrimaryContainer),
        ),
      ),
    );
  }
}
