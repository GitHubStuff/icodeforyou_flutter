// programs/widgetbook_workspace/lib/packages/ping_pong/ball_caption.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:ping_pong/ping_pong.dart' show BallCaption, PingPongBall;
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/ping_pong/class_stage.dart'
    show ClassStage;

/// [BallCaption] on a ball, with its three lines set by knobs.
@widgetbook.UseCase(name: 'Interactive', type: BallCaption)
Widget buildBallCaptionInteractive(BuildContext context) {
  final radius = context.knobs.double.slider(
    label: 'Radius',
    initialValue: 90,
    min: 20,
    max: 160,
  );
  final header = context.knobs.string(label: 'Header', initialValue: 'Top');
  final banner = context.knobs.string(
    label: 'Banner',
    initialValue: 'The widest line',
  );
  final footer = context.knobs.string(label: 'Footer', initialValue: 'Bottom');

  return ClassStage(
    children: [
      _SampleBall(
        radius: radius,
        child: BallCaption(
          diameter: radius * 2,
          header: Text(header),
          banner: Text(banner),
          footer: Text(footer),
        ),
      ),
    ],
  );
}

/// Balls outside an arena, with and without a caption.
@widgetbook.UseCase(name: 'Gallery', type: PingPongBall)
Widget buildPingPongBallGallery(BuildContext context) => const ClassStage(
  children: [
    _SampleBall(radius: 24, child: Icon(Icons.star)),
    _SampleBall(radius: 48, child: Center(child: Text('Text'))),
    _SampleBall(
      radius: 72,
      child: BallCaption(diameter: 144, banner: Text('BallCaption')),
    ),
  ],
);

class _SampleBall extends StatelessWidget {
  const new({required this.radius, required this.child});

  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return PingPongBall(
      radius: radius,
      border: colors.outline,
      child: ColoredBox(color: colors.primaryContainer, child: child),
    );
  }
}
