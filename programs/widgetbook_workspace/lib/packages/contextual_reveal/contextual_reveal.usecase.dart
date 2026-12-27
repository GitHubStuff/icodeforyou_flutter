// programs/widgetbook_workspace/lib/packages/contextual_reveal/contextual_reveal.usecase.dart
import 'package:contextual_reveal/contextual_reveal.dart'
    show ContextualReveal, ContextualRevealPresentation;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// Different content for each gesture, on a selectable double-tap surface.
@widgetbook.UseCase(name: 'Interactive', type: ContextualReveal)
Widget buildContextualRevealInteractive(BuildContext context) {
  final presentation = context.knobs.object
      .dropdown<ContextualRevealPresentation>(
        label: 'Double-tap presentation',
        options: ContextualRevealPresentation.values,
        initialOption: ContextualRevealPresentation.dialog,
        labelBuilder: (presentation) => presentation.name,
      );
  final tapText = context.knobs.string(
    label: 'Tap text',
    initialValue: 'Shown briefly',
  );
  final longPressText = context.knobs.string(
    label: 'Long-press text',
    initialValue: 'Shown while you hold',
  );

  return _Stage(
    child: _CenteredWrap(
      children: [
        ContextualReveal(
          tapContent: _TextCard(tapText),
          longPressContent: _TextCard(longPressText),
          doubleTapContent: const _CounterCard(),
          doubleTapPresentation: presentation,
          child: const _Anchor('Tap, hold or double-tap'),
        ),
      ],
    ),
  );
}

/// One anchor per double-tap surface; double-tap each to compare them.
@widgetbook.UseCase(name: 'Presentation Gallery', type: ContextualReveal)
Widget buildContextualRevealPresentationGallery(BuildContext context) {
  return _Stage(
    child: _CenteredWrap(
      children: [
        for (final presentation in ContextualRevealPresentation.values)
          ContextualReveal(
            tapContent: _TextCard('Double-tap for ${presentation.name}'),
            longPressContent: _TextCard('Double-tap for ${presentation.name}'),
            doubleTapContent: const _CounterCard(),
            doubleTapPresentation: presentation,
            child: _Anchor(presentation.name),
          ),
      ],
    ),
  );
}

/// The same content for all three gestures.
@widgetbook.UseCase(name: 'Shared Content', type: ContextualReveal)
Widget buildContextualRevealSharedContent(BuildContext context) {
  return const _Stage(
    child: _CenteredWrap(
      children: [
        ContextualReveal.shared(
          content: _TextCard('The same for every gesture'),
          child: _Anchor('Tap, hold or double-tap'),
        ),
      ],
    ),
  );
}

/// Anchors at the edges, where the popover drops below its anchor or is
/// pulled back to stay on screen.
@widgetbook.UseCase(name: 'Placement Gallery', type: ContextualReveal)
Widget buildContextualRevealPlacementGallery(BuildContext context) {
  const placements = [
    (label: 'Top left', alignment: Alignment.topLeft),
    (label: 'Top right', alignment: Alignment.topRight),
    (label: 'Center', alignment: Alignment.center),
    (label: 'Bottom left', alignment: Alignment.bottomLeft),
    (label: 'Bottom right', alignment: Alignment.bottomRight),
  ];

  return _Stage(
    child: Stack(
      children: [
        for (final (:label, :alignment) in placements)
          Align(
            alignment: alignment,
            child: ContextualReveal.shared(
              content: const _TextCard('Wider than the anchor it belongs to'),
              doubleTapPresentation: ContextualRevealPresentation.popover,
              child: _Anchor(label),
            ),
          ),
      ],
    ),
  );
}

/// Backdrop with a [Navigator] of its own.
///
/// Popovers and pages are built by the nearest [Navigator]. Hosting one here
/// keeps them below Widgetbook's addons, so they follow the selected theme.
final class _Stage extends StatelessWidget {
  const _Stage({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Navigator(
      pages: [
        MaterialPage<void>(
          child: Material(
            child: Padding(padding: const EdgeInsets.all(8), child: child),
          ),
        ),
      ],
      // The stage is the only page and is never removed.
      onDidRemovePage: (_) {},
    );
  }
}

/// [children] centered, wrapping where they run out of width.
final class _CenteredWrap extends StatelessWidget {
  const _CenteredWrap({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 24,
        runSpacing: 24,
        children: children,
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

/// Passive content: a card with a line of text.
final class _TextCard extends StatelessWidget {
  const _TextCard(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(padding: const EdgeInsets.all(16), child: Text(text)),
    );
  }
}

/// Interactive content: a button that counts its own presses.
final class _CounterCard extends StatefulWidget {
  const _CounterCard();

  @override
  State<_CounterCard> createState() => _CounterCardState();
}

final class _CounterCardState extends State<_CounterCard> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: () => setState(() => _count++),
          child: Text('Pressed $_count times'),
        ),
      ),
    );
  }
}
