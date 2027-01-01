// programs/widgetbook_workspace/lib/packages/ping_pong_arena/ping_pong_ball.usecase.dart

import 'package:haptic_intensity/haptic_intensity.dart' show HapticIntensity;
import 'package:material_ui/material_ui.dart';
import 'package:ping_pong_arena/ping_pong_arena.dart' show PingPongBall;
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/ping_pong_arena/demo_ball.dart'
    show demoBall;

/// One [PingPongBall] outside an arena, with knobs for its looks.
@widgetbook.UseCase(name: 'Interactive', type: PingPongBall)
Widget buildPingPongBallInteractive(BuildContext context) {
  final radius = context.knobs.double.slider(
    label: 'Radius',
    initialValue: 64,
    min: 8,
    max: 160,
  );
  final color = context.knobs.color(label: 'Color', initialValue: Colors.amber);
  final border = context.knobs.color(
    label: 'Border',
    initialValue: Colors.brown,
  );
  final haptic = context.knobs.object.dropdown<HapticIntensity>(
    label: 'Haptic',
    options: HapticIntensity.values,
    initialOption: HapticIntensity.lightImpact,
    labelBuilder: (haptic) => haptic.name,
  );

  return Material(
    child: Center(
      child: _TapCounter(
        builder: (taps, onTap) => PingPongBall(
          id: 1,
          radius: radius,
          color: color,
          border: border,
          haptic: haptic,
          onTap: onTap,
          child: Center(child: Text('$taps')),
        ),
      ),
    ),
  );
}

/// [PingPongBall] in five sizes.
@widgetbook.UseCase(name: 'Size Gallery', type: PingPongBall)
Widget buildPingPongBallSizeGallery(BuildContext context) {
  const radii = <double>[16, 24, 32, 48, 64];

  return Material(
    child: Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 16,
        children: [
          for (final (index, radius) in radii.indexed)
            demoBall(index + 1, radius: radius),
        ],
      ),
    ),
  );
}

/// Counts the taps on what [builder] builds.
class _TapCounter extends StatefulWidget {
  const new({required this.builder});

  final Widget Function(int taps, VoidCallback onTap) builder;

  @override
  State<_TapCounter> createState() => _TapCounterState();
}

class _TapCounterState extends State<_TapCounter> {
  int _taps = 0;

  @override
  Widget build(BuildContext context) =>
      widget.builder(_taps, () => setState(() => _taps++));
}
