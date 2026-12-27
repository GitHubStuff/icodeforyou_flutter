// programs/widgetbook_workspace/lib/packages/anchored/anchored.usecase.dart
import 'package:anchored/anchored.dart' show Anchored;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const double _maxOffset = 48;
const Size _anchorSize = Size(96, 64);
const double _markerExtent = 20;

const List<Alignment> _alignments = [
  Alignment.topLeft,
  Alignment.topCenter,
  Alignment.topRight,
  Alignment.centerLeft,
  Alignment.center,
  Alignment.centerRight,
  Alignment.bottomLeft,
  Alignment.bottomCenter,
  Alignment.bottomRight,
];

/// Interactive [Anchored] with knobs for the alignment, the offset and the
/// sizes of the anchor and the child.
@widgetbook.UseCase(name: 'Interactive', type: Anchored)
Widget buildAnchoredInteractive(BuildContext context) {
  final alignment = context.knobs.object.dropdown<Alignment>(
    label: 'Alignment',
    options: _alignments,
    initialOption: Alignment.topRight,
    labelBuilder: (alignment) => '$alignment',
  );
  final offset = Offset(
    _sliderKnob(
      context,
      label: 'Offset x',
      initialValue: 8,
      min: -_maxOffset,
      max: _maxOffset,
    ),
    _sliderKnob(
      context,
      label: 'Offset y',
      initialValue: -8,
      min: -_maxOffset,
      max: _maxOffset,
    ),
  );
  final anchorSize = Size(
    _sliderKnob(
      context,
      label: 'Anchor width',
      initialValue: 160,
      min: 80,
      max: 240,
    ),
    _sliderKnob(
      context,
      label: 'Anchor height',
      initialValue: 120,
      min: 80,
      max: 240,
    ),
  );
  final childExtent = _sliderKnob(
    context,
    label: 'Child size',
    initialValue: 32,
    min: 8,
    max: 80,
  );

  return _Stage(
    children: [
      Anchored(
        alignment: alignment,
        offset: offset,
        toAnchor: _Anchor(size: anchorSize),
        child: _Marker(extent: childExtent),
      ),
    ],
  );
}

/// The child at each of the nine standard alignments, with no offset.
@widgetbook.UseCase(name: 'Alignment Gallery', type: Anchored)
Widget buildAnchoredAlignmentGallery(BuildContext context) {
  return _Stage(
    children: [
      for (final alignment in _alignments)
        _Captioned(
          caption: '$alignment',
          child: Anchored(
            alignment: alignment,
            toAnchor: const _Anchor(),
            child: const _Marker(),
          ),
        ),
    ],
  );
}

/// The child at the top right, nudged inwards, not at all and outwards.
@widgetbook.UseCase(name: 'Offset Gallery', type: Anchored)
Widget buildAnchoredOffsetGallery(BuildContext context) {
  const offsets = [
    (caption: 'Inset (-8, 8)', offset: Offset(-8, 8)),
    (caption: 'None (0, 0)', offset: Offset.zero),
    (caption: 'Overhang (8, -8)', offset: Offset(8, -8)),
  ];

  return _Stage(
    children: [
      for (final (:caption, :offset) in offsets)
        _Captioned(
          caption: caption,
          child: Anchored(
            alignment: Alignment.topRight,
            offset: offset,
            toAnchor: const _Anchor(),
            child: const _Marker(),
          ),
        ),
    ],
  );
}

/// An unread count overhanging an icon.
@widgetbook.UseCase(name: 'Badge', type: Anchored)
Widget buildAnchoredBadge(BuildContext context) {
  final count = context.knobs.int.slider(
    label: 'Count',
    initialValue: 3,
    min: 1,
    max: 99,
  );

  return _Stage(
    children: [
      Anchored(
        alignment: Alignment.topRight,
        offset: const Offset(4, -4),
        toAnchor: const Icon(Icons.notifications, size: 64),
        child: _CountBadge(count: count),
      ),
    ],
  );
}

double _sliderKnob(
  BuildContext context, {
  required String label,
  required double initialValue,
  required double min,
  required double max,
}) {
  return context.knobs.double.slider(
    label: label,
    initialValue: initialValue,
    min: min,
    max: max,
  );
}

/// Backdrop that centers its children, with room for them to overhang.
final class _Stage extends StatelessWidget {
  const _Stage({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(_maxOffset),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 528),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 24,
              runSpacing: 32,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

/// [child] above a [caption], in a column of fixed width.
final class _Captioned extends StatelessWidget {
  const _Captioned({required this.caption, required this.child});

  final String caption;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          child,
          Text(
            caption,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// The box a child is anchored to.
final class _Anchor extends StatelessWidget {
  const _Anchor({this.size = _anchorSize});

  final Size size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.fromSize(
      size: size,
      child: ColoredBox(
        color: Theme.of(context).colorScheme.primaryContainer,
      ),
    );
  }
}

/// The square being positioned; translucent, so the anchor's edge shows
/// through it.
final class _Marker extends StatelessWidget {
  const _Marker({this.extent = _markerExtent});

  final double extent;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: extent,
      child: ColoredBox(
        color: Theme.of(context).colorScheme.error.withValues(alpha: 0.7),
      ),
    );
  }
}

final class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: colors.error,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          '$count',
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(color: colors.onError),
        ),
      ),
    );
  }
}
