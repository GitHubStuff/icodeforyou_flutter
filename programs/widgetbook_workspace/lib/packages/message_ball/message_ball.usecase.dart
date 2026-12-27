// programs/widgetbook_workspace/lib/packages/message_ball/message_ball.usecase.dart
import 'package:haptic_intensity/haptic_intensity.dart' show HapticIntensity;
import 'package:material_ui/material_ui.dart';
import 'package:message_ball/message_ball.dart' show MessageBall;
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const Color _ballColor = Colors.indigo;
const double _ballRadius = 100;

/// A [MessageBall] with a knob for every parameter, a tap counter, and an
/// optional overlay of the three bands.
@widgetbook.UseCase(name: 'Interactive', type: MessageBall)
Widget buildMessageBallInteractive(BuildContext context) {
  final top = context.knobs.string(
    label: 'Top line',
    initialValue: 'You have',
  );
  final middle = context.knobs.string(
    label: 'Middle line',
    initialValue: '12',
  );
  final bottom = context.knobs.string(
    label: 'Bottom line',
    initialValue: 'messages',
  );
  final outerFontSize = context.knobs.double.slider(
    label: 'Top and bottom font size',
    initialValue: 14,
    min: 8,
    max: 72,
  );
  final middleFontSize = context.knobs.double.slider(
    label: 'Middle font size',
    initialValue: 32,
    min: 8,
    max: 144,
  );
  final textColor = context.knobs.color(label: 'Text color');
  final color = context.knobs.color(
    label: 'Ball color',
    initialValue: _ballColor,
  );
  final radius = context.knobs.double.slider(
    label: 'Radius',
    initialValue: _ballRadius,
    min: 20,
    max: 200,
  );
  final haptic = context.knobs.object.dropdown<HapticIntensity>(
    label: 'Haptic',
    options: HapticIntensity.values,
    initialOption: HapticIntensity.none,
    labelBuilder: (intensity) => intensity.name,
  );
  final isEnabled = context.knobs.boolean(
    label: 'Enabled',
    initialValue: true,
  );
  final showBands = context.knobs.boolean(label: 'Show bands');

  return _Stage(
    children: [
      _TapCounter(
        builder: (onTap) => _BandOverlay(
          isVisible: showBands,
          child: MessageBall(
            topLine: _Line(top, fontSize: outerFontSize, color: textColor),
            middleLine: _Line(
              middle,
              fontSize: middleFontSize,
              color: textColor,
            ),
            bottomLine: _Line(
              bottom,
              fontSize: outerFontSize,
              color: textColor,
            ),
            color: color,
            radius: radius,
            haptic: haptic,
            onTap: isEnabled ? onTap : null,
          ),
        ),
      ),
    ],
  );
}

/// Small, large and very long lines with their bands drawn on top, to check
/// that every line stays centered in its band and inside the circle.
@widgetbook.UseCase(name: 'Bands', type: MessageBall)
Widget buildMessageBallBands(BuildContext context) {
  const longText = 'A line that is far too long to fit inside the ball';

  return const _Stage(
    children: [
      _Captioned(
        caption: 'Natural size',
        child: _BandOverlay(
          child: MessageBall(
            topLine: _Line('Top'),
            middleLine: _Line('Middle', fontSize: 24),
            bottomLine: _Line('Bottom'),
            color: _ballColor,
            radius: _ballRadius,
          ),
        ),
      ),
      _Captioned(
        caption: 'Too tall: shrinks to the band height',
        child: _BandOverlay(
          child: MessageBall(
            topLine: _Line('Top', fontSize: 96),
            middleLine: _Line('Mid', fontSize: 96),
            bottomLine: _Line('End', fontSize: 96),
            color: _ballColor,
            radius: _ballRadius,
          ),
        ),
      ),
      _Captioned(
        caption: 'Too wide: shrinks to the circle width',
        child: _BandOverlay(
          child: MessageBall(
            topLine: _Line(longText),
            middleLine: _Line(longText),
            bottomLine: _Line(longText),
            color: _ballColor,
            radius: _ballRadius,
          ),
        ),
      ),
    ],
  );
}

/// The same lines at several radii. The font sizes never change, so the lines
/// shrink only where the ball becomes too small for them.
@widgetbook.UseCase(name: 'Sizes', type: MessageBall)
Widget buildMessageBallSizes(BuildContext context) {
  return _Stage(
    children: [
      for (final radius in const <double>[30, 50, 80, 120, 160])
        _Captioned(
          caption: 'radius: ${radius.toInt()}',
          child: MessageBall(
            topLine: const _Line('You have'),
            middleLine: const _Line('12', fontSize: 32),
            bottomLine: const _Line('messages'),
            color: _ballColor,
            radius: radius,
          ),
        ),
    ],
  );
}

/// Lines that are not plain text: icons, a row, and an empty line.
@widgetbook.UseCase(name: 'Content', type: MessageBall)
Widget buildMessageBallContent(BuildContext context) {
  return const _Stage(
    children: [
      _Captioned(
        caption: 'Icons',
        child: MessageBall(
          topLine: Icon(Icons.star, color: Colors.white),
          middleLine: Icon(Icons.mail, color: Colors.white, size: 40),
          bottomLine: Icon(Icons.expand_more, color: Colors.white),
          color: Colors.teal,
          radius: _ballRadius,
        ),
      ),
      _Captioned(
        caption: 'Icon and text in a row',
        child: MessageBall(
          topLine: _Line('Inbox'),
          middleLine: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Icon(Icons.mail, color: Colors.white, size: 32),
              _Line('12', fontSize: 32),
            ],
          ),
          bottomLine: _Line('unread'),
          color: Colors.deepOrange,
          radius: _ballRadius,
        ),
      ),
      _Captioned(
        caption: 'Middle line only',
        child: MessageBall(
          topLine: SizedBox.shrink(),
          middleLine: _Line('Go', fontSize: 36),
          bottomLine: SizedBox.shrink(),
          color: Colors.green,
          radius: _ballRadius,
        ),
      ),
    ],
  );
}

/// One tappable ball per [HapticIntensity], plus a disabled one. Feeling the
/// haptics takes a physical device.
@widgetbook.UseCase(name: 'Haptics', type: MessageBall)
Widget buildMessageBallHaptics(BuildContext context) {
  return _Stage(
    children: [
      for (final haptic in HapticIntensity.values)
        _TapCounter(
          builder: (onTap) => MessageBall(
            topLine: const _Line('haptic'),
            middleLine: _Line(haptic.name, fontSize: 24),
            bottomLine: const _Line('tap me'),
            color: _ballColor,
            radius: _ballRadius,
            haptic: haptic,
            onTap: onTap,
          ),
        ),
      const _Captioned(
        caption: 'onTap: null',
        child: MessageBall(
          topLine: _Line('haptic'),
          middleLine: _Line('disabled', fontSize: 24),
          bottomLine: _Line('no effect'),
          color: Colors.grey,
          radius: _ballRadius,
          haptic: HapticIntensity.heavy,
        ),
      ),
    ],
  );
}

/// Scrollable, centered backdrop that wraps its [children] onto rows.
final class _Stage extends StatelessWidget {
  const _Stage({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 24,
            runSpacing: 24,
            children: children,
          ),
        ),
      ),
    );
  }
}

/// Text for a line of the ball, white unless told otherwise.
final class _Line extends StatelessWidget {
  const _Line(this.text, {this.fontSize = 14, this.color = Colors.white});

  final String text;
  final double fontSize;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(color: color, fontSize: fontSize),
    );
  }
}

/// Shows [caption] below [child].
final class _Captioned extends StatelessWidget {
  const _Captioned({required this.caption, required this.child});

  final String caption;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [child, Text(caption)],
    );
  }
}

/// Counts the calls to the callback it hands to [builder], and shows the
/// count below the built widget.
final class _TapCounter extends StatefulWidget {
  const _TapCounter({required this.builder});

  final Widget Function(VoidCallback onTap) builder;

  @override
  State<_TapCounter> createState() => _TapCounterState();
}

final class _TapCounterState extends State<_TapCounter> {
  int _taps = 0;

  void _increment() => setState(() => _taps++);

  @override
  Widget build(BuildContext context) {
    return _Captioned(
      caption: 'Taps: $_taps',
      child: widget.builder(_increment),
    );
  }
}

/// Paints the three specified bands over [child] without blocking its taps.
final class _BandOverlay extends StatelessWidget {
  const _BandOverlay({required this.child, this.isVisible = true});

  final Widget child;
  final bool isVisible;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: isVisible ? const _BandPainter() : null,
      child: child,
    );
  }
}

/// Paints each band across the full width of the ball.
///
/// The fractions are the specified ones, stated here independently of the
/// package so that a wrong band in the package shows up as a mismatch.
final class _BandPainter extends CustomPainter {
  const _BandPainter();

  static const List<({double start, double end})> _bands = [
    (start: 0.20, end: 0.30),
    (start: 0.40, end: 0.60),
    (start: 0.65, end: 0.75),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.amber.withValues(alpha: 0.35);

    for (final (:start, :end) in _bands) {
      canvas.drawRect(
        Rect.fromLTRB(
          0,
          start * size.height,
          size.width,
          end * size.height,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_BandPainter oldDelegate) => false;

  @override
  bool hitTest(Offset position) => false;
}
