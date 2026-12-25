// packages/message_ball/lib/src/message_ball.dart
import 'dart:math' as math show max, sqrt;

import 'package:flutter/widgets.dart';
import 'package:haptic_intensity/haptic_intensity.dart' show HapticIntensity;

/// A solid, tappable circle that shows three centered lines of content.
///
/// Each line is centered in its own horizontal band, measured from the top
/// of the ball:
///
/// | Line         | Band      |
/// |--------------|-----------|
/// | [topLine]    | 20% - 30% |
/// | [middleLine] | 40% - 60% |
/// | [bottomLine] | 65% - 75% |
///
/// A line keeps its natural size and is scaled down, never up, when it is too
/// large for its band. Bands are only as wide as the circle is at that height,
/// so a line never crosses the edge of the ball.
///
/// Lines are laid out without size limits before being scaled, so a [Text]
/// stays on one line, and a widget that expands to fill its parent must be
/// given a size of its own.
///
/// ```dart
/// MessageBall(
///   topLine: const Text('You have'),
///   middleLine: const Text('12'),
///   bottomLine: const Text('messages'),
///   color: Colors.indigo,
///   radius: 80,
///   haptic: .light,
///   onTap: openMessages,
/// )
/// ```
///
/// A parent that forces a size on its children overrides [radius]; wrap the
/// ball in a [Center] or an [Align] there.
class MessageBall extends StatelessWidget {
  /// Creates a ball of the given [radius], which must be greater than zero.
  const MessageBall({
    required this.topLine,
    required this.middleLine,
    required this.bottomLine,
    required this.color,
    required this.radius,
    this.haptic = .none,
    this.onTap,
    super.key,
  }) : assert(radius > 0, 'radius must be greater than zero');

  /// The content centered between 20% and 30% from the top.
  final Widget topLine;

  /// The content centered between 40% and 60% from the top.
  final Widget middleLine;

  /// The content centered between 65% and 75% from the top.
  final Widget bottomLine;

  /// The color that fills the ball.
  final Color color;

  /// The distance from the center of the ball to its edge.
  final double radius;

  /// The feedback fired immediately before [onTap] is called.
  final HapticIntensity haptic;

  /// Called when the ball is tapped inside the circle.
  ///
  /// When `null` the ball ignores taps and gives no [haptic] feedback.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final diameter = radius * 2;

    return Semantics(
      container: true,
      button: onTap != null,
      child: GestureDetector(
        onTap: haptic.wrap(onTap),
        child: DecoratedBox(
          // A circular decoration also limits hit testing to the circle.
          decoration: BoxDecoration(color: color, shape: .circle),
          child: SizedBox.square(
            dimension: diameter,
            child: Stack(
              children: [
                _BandedLine(band: .top, diameter: diameter, child: topLine),
                _BandedLine(
                  band: .middle,
                  diameter: diameter,
                  child: middleLine,
                ),
                _BandedLine(
                  band: .bottom,
                  diameter: diameter,
                  child: bottomLine,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Centers [child] in its [band], scaling it down only when it does not fit.
class _BandedLine extends StatelessWidget {
  const _BandedLine({
    required this.band,
    required this.diameter,
    required this.child,
  });

  final _Band band;
  final double diameter;
  final Widget child;

  @override
  Widget build(BuildContext context) => Positioned.fromRect(
    rect: band.rectWithin(diameter),
    child: FittedBox(fit: .scaleDown, child: child),
  );
}

/// The horizontal slices of the ball that hold its lines.
///
/// [start] and [end] are fractions of the diameter, measured from the top.
enum _Band {
  // top(start: 0.10, end: 0.28),
  // middle(start: 0.30, end: 0.70),
  // bottom(start: 0.72, end: 0.90);

  // top(start: 0.12, end: 0.30),
  // middle(start: 0.31, end: 0.69),
  // bottom(start: 0.70, end: 0.88);

  top(start: 0.14, end: 0.32),
  middle(start: 0.32, end: 0.68),
  bottom(start: 0.68, end: 0.86);

  const _Band({required this.start, required this.end});

  static const double _center = 0.5;

  final double start;
  final double end;

  /// The largest centered rectangle of this band inside a circle of
  /// [diameter].
  Rect rectWithin(double diameter) => Rect.fromCenter(
    center: Offset(_center, (start + end) / 2) * diameter,
    width: _widthFraction * diameter,
    height: (end - start) * diameter,
  );

  /// The width of the circle, as a fraction of its diameter, at whichever
  /// edge of this band is farther from the center.
  double get _widthFraction {
    final distance = math.max((_center - start).abs(), (_center - end).abs());

    return 2 * math.sqrt(_center * _center - distance * distance);
  }
}
