// packages/ping_pong/lib/src/ball_caption.dart

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// A circular overlay container that positions up to three optional widgets
/// vertically across horizontal bands within a given [diameter].
///
/// The layout splits the circle vertically into three slots—[header], [banner],
/// and [footer]—separated by proportional gaps. Each child is placed inside a
/// slot sized to the circle's inscribed horizontal chord at that elevation and
/// scaled down via [BoxFit.scaleDown] if it exceeds the available space.
///
/// Hit testing is disabled via [IgnorePointer] so touch and pointer events pass
/// through to widgets underneath.
///
/// See also:
///
///  * [ClipOval], which clips the internal column to a circle.
///  * [FittedBox], used internally to scale slot contents down to fit chords.
class BallCaption extends StatelessWidget {
  /// Creates a circular caption container with optional [header], [banner],
  /// and [footer] slots.
  ///
  /// The [diameter] must be strictly greater than zero.
  const BallCaption({
    required this.diameter,
    super.key,
    this.header,
    this.banner,
    this.footer,
  }) : assert(diameter > 0, 'Diameter must be greater than zero.');

  /// The diameter of the bounding circle, in logical pixels.
  ///
  /// Must be positive. Determines the total width and height of the widget,
  /// as well as the geometric bounds calculated for the inscribed slots.
  final double diameter;

  /// An optional widget positioned in the top vertical third of the circle.
  ///
  /// Constrained horizontally by the inscribed chord near the top pole.
  final Widget? header;

  /// An optional widget positioned across the horizontal center of the circle.
  ///
  /// Has access to the widest chord capacity among all three slots.
  final Widget? banner;

  /// An optional widget positioned in the bottom vertical third of the circle.
  ///
  /// Constrained horizontally by the inscribed chord near the bottom pole.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final metrics = _CircleBandMetrics.fromDiameter(diameter);

    return IgnorePointer(
      child: SizedBox(
        width: diameter,
        height: diameter,
        child: ClipOval(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              _InscribedBandSlot(
                width: metrics.polarWidth,
                height: metrics.slotHeight,
                child: header,
              ),
              SizedBox(height: metrics.gap),
              _InscribedBandSlot(
                width: metrics.centerWidth,
                height: metrics.slotHeight,
                child: banner,
              ),
              SizedBox(height: metrics.gap),
              _InscribedBandSlot(
                width: metrics.polarWidth,
                height: metrics.slotHeight,
                child: footer,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A fixed-size slot that centers and scales down [child] to fit within
/// [width] and [height].
///
/// If [child] is `null`, renders a [SizedBox.shrink].
class _InscribedBandSlot extends StatelessWidget {
  /// Creates an inscribed slot with fixed dimensions.
  const _InscribedBandSlot({
    required this.width,
    required this.height,
    required this.child,
  });

  /// The maximum horizontal chord width available for the slot.
  final double width;

  /// The vertical height allocated for the band.
  final double height;

  /// The widget to display within the band, scaled down if needed.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Center(
        child: child != null
            ? FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.center,
                child: child,
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}

/// Pre-calculated spatial constraints for the circular layout bands.
///
/// Derives chord widths, band heights, and separation gaps from a single
/// circular diameter using circle geometry ($x^2 + y^2 = r^2$).
@immutable
class _CircleBandMetrics {
  /// Creates an immutable set of spatial metrics for band slots.
  const _CircleBandMetrics({
    required this.slotHeight,
    required this.centerWidth,
    required this.polarWidth,
    required this.gap,
  });

  /// Computes inscribed boundary metrics for a circle of [diameter].
  ///
  /// Allocates 4% of [diameter] to each inter-band gap and evenly divides the
  /// remaining height among three slots. Polar widths are sampled at 85% depth
  /// to ensure rectangular child bounds do not clip along circular arcs.
  ///
  /// Throws an [AssertionError] if [diameter] is not strictly positive.
  factory _CircleBandMetrics.fromDiameter(double diameter) {
    assert(diameter > 0, 'Diameter must be positive.');
    final radius = diameter / 2.0;

    // 4% of diameter reserved for inter-band separation.
    final gap = diameter * 0.04;
    final slotHeight = (diameter - (2.0 * gap)) / 3.0;

    // Middle third is narrowest at its upper and lower boundaries.
    final halfSlot = slotHeight / 2.0;
    final centerChord = math.sqrt(
      math.max(0.0, (radius * radius) - (halfSlot * halfSlot)),
    );
    final centerWidth = 2.0 * centerChord;

    // Polar thirds narrow toward the poles. We calculate chord capacity at
    // 85% into the polar band to prevent rectangular corner clipping.
    final polarBoundY = halfSlot + gap + (slotHeight * 0.85);
    final clampedY = math.min(radius * 0.98, polarBoundY);
    final polarChord = math.sqrt(
      math.max(0.0, (radius * radius) - (clampedY * clampedY)),
    );
    final polarWidth = 2.0 * polarChord;

    return _CircleBandMetrics(
      slotHeight: slotHeight,
      centerWidth: centerWidth,
      polarWidth: polarWidth,
      gap: gap,
    );
  }

  /// The uniform height allocated to each of the three horizontal bands.
  final double slotHeight;

  /// The maximum chord width across the center horizontal band.
  final double centerWidth;

  /// The safe horizontal chord width available to the top and bottom bands.
  final double polarWidth;

  /// The vertical space separating adjacent bands.
  final double gap;
}
