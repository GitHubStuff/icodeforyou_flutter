// packages/message_ball/lib/src/message_ball.dart
import 'dart:math' as math show max, sqrt, sqrt2;

import 'package:flutter/widgets.dart';
import 'package:haptic_intensity/haptic_intensity.dart' show HapticIntensity;

/// A solid, tappable circle that shows three centered lines of content.
///
/// [middleLine] sits in the center of the ball, with [topLine] exactly 8
/// logical pixels above it and [bottomLine] exactly 8 below it.
///
/// A line keeps its natural size and is scaled down, never up, when it is too
/// large. Together the lines and the gaps never grow taller than the largest
/// square that fits in the ball, and [middleLine] may grow 35% taller than
/// the other two. No line crosses the edge of the ball.
///
/// The gaps are never scaled, so a ball with a [radius] below 12 has no room
/// left for its lines and shows only its [color].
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
  const new({
    required this.topLine,
    required this.middleLine,
    required this.bottomLine,
    required this.color,
    required this.radius,
    this.haptic = .none,
    this.onTap,
    super.key,
  }) : assert(radius > 0, 'radius must be greater than zero');

  /// The content shown 8 logical pixels above [middleLine].
  final Widget topLine;

  /// The content shown in the center of the ball.
  final Widget middleLine;

  /// The content shown 8 logical pixels below [middleLine].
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
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: onTap != null,
    child: GestureDetector(
      onTap: haptic.wrap(onTap),
      child: DecoratedBox(
        // A circular decoration also limits hit testing to the circle.
        decoration: BoxDecoration(color: color, shape: .circle),
        child: SizedBox.square(
          dimension: radius * 2,
          child: CustomMultiChildLayout(
            delegate: _LinesLayout(),
            children: [
              _line(.top, topLine),
              _line(.middle, middleLine),
              _line(.bottom, bottomLine),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _line(_Line id, Widget child) => LayoutId(
    id: id,
    child: FittedBox(fit: .scaleDown, child: child),
  );
}

/// Identifies the lines of the ball to [_LinesLayout].
enum _Line { top, middle, bottom }

/// Centers the middle line and places the other two a fixed gap away from it.
class _LinesLayout extends MultiChildLayoutDelegate {
  /// The space above and below the middle line, in logical pixels.
  static const double _gap = 8;

  /// How tall the middle line may grow, relative to the other two.
  static const double _middleRatio = 1.35;

  @override
  void performLayout(Size size) {
    final radius = size.shortestSide / 2;
    // The side of the largest square inside the circle. It is also the width
    // of the circle at the top and bottom edges of that square.
    final side = radius * math.sqrt2;
    final outerHeight = math.max<double>(
      0,
      (side - 2 * _gap) / (2 + _middleRatio),
    );
    final middleHeight = outerHeight * _middleRatio;

    final outerLimits = BoxConstraints(maxWidth: side, maxHeight: outerHeight);
    final top = layoutChild(_Line.top, outerLimits);
    final bottom = layoutChild(_Line.bottom, outerLimits);
    final middle = layoutChild(
      _Line.middle,
      BoxConstraints(
        maxWidth: _circleWidthAt(middleHeight / 2, radius),
        maxHeight: middleHeight,
      ),
    );

    final center = size.center(Offset.zero);
    final middleTop = center.dy - middle.height / 2;
    final middleBottom = center.dy + middle.height / 2;

    positionChild(
      _Line.top,
      Offset(center.dx - top.width / 2, middleTop - _gap - top.height),
    );
    positionChild(
      _Line.middle,
      Offset(center.dx - middle.width / 2, middleTop),
    );
    positionChild(
      _Line.bottom,
      Offset(center.dx - bottom.width / 2, middleBottom + _gap),
    );
  }

  /// The width of a circle of [radius] at [distance] from its center.
  static double _circleWidthAt(double distance, double radius) =>
      2 * math.sqrt(radius * radius - distance * distance);

  @override
  bool shouldRelayout(_LinesLayout oldDelegate) => false;
}
