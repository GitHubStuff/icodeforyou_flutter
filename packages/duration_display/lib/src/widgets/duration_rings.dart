// packages/duration_display/lib/src/widgets/duration_rings.dart

import 'dart:math' as math;

import 'package:duration_display/src/format/ring_fill.dart';
import 'package:duration_display/src/format/visible_duration.dart';
import 'package:duration_display/src/theme/duration_display_theme.dart';
import 'package:duration_display/src/widgets/captioned.dart';
import 'package:duration_display/src/widgets/duration_look.dart';
import 'package:flutter/widgets.dart';

/// A duration with each number in a ring that fills toward the next larger
/// unit.
///
/// The rings wrap to another line when there is not enough room.
class DurationRings extends DurationLook {
  /// Creates a row of rings.
  const new({required super.value, super.format, super.labels, super.key});

  static const double _diameter = 72;

  @override
  Widget buildLook(BuildContext context, VisibleDuration visible) {
    final theme = DurationDisplayTheme.of(context);
    final diameter = MediaQuery.textScalerOf(context).scale(_diameter);

    return Wrap(
      spacing: theme.spacing,
      runSpacing: theme.spacing,
      children: [
        for (final part in visible.parts)
          Captioned(
            caption: labels.name(part.unit, part.value),
            captionStyle: theme.captionStyle,
            child: CustomPaint(
              painter: RingPainter(
                fill: ringFill(part, format),
                color: theme.ringColor,
                trackColor: theme.ringTrackColor,
              ),
              child: SizedBox.square(
                dimension: diameter,
                child: Padding(
                  padding: const EdgeInsets.all(RingPainter.width * 2),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${visible.signOf(part)}${part.value}',
                      style: theme.ringNumberStyle,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Paints a ring that is filled clockwise from the top.
class RingPainter extends CustomPainter {
  /// Creates a painter for a ring that is [fill] full, from 0 to 1.
  const new({
    required this.fill,
    required this.color,
    required this.trackColor,
  });

  /// The thickness of the ring.
  static const double width = 6;

  /// How full the ring is, from 0 to 1.
  final double fill;

  /// The color of the filled part.
  final Color color;

  /// The color of the empty part.
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final ring = (Offset.zero & size).deflate(width / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;

    canvas.drawOval(ring, paint..color = trackColor);
    if (fill <= 0) return;
    canvas.drawArc(
      ring,
      -math.pi / 2,
      2 * math.pi * fill,
      false,
      paint..color = color,
    );
  }

  @override
  bool shouldRepaint(RingPainter oldDelegate) =>
      fill != oldDelegate.fill ||
      color != oldDelegate.color ||
      trackColor != oldDelegate.trackColor;
}
