// programs/widgetbook_workspace/lib/packages/analog_clock_widget/clock_style.usecase.dart

import 'package:analog_clock_widget/analog_clock_widget.dart'
    show AnalogClock, ClockFaceStyle, ClockStyle, HandStyle;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/analog_clock_widget/class_stage.dart'
    show ClassStage;

const double _radius = 70;

/// [ClockStyle.defaultStyle] beside a style made from it with `copyWith`.
@widgetbook.UseCase(name: 'copyWith', type: ClockStyle)
Widget buildClockStyleCopyWith(BuildContext context) {
  final faceColor = context.knobs.color(
    label: 'faceColor',
    initialValue: Colors.amber,
  );
  final showNumbers = context.knobs.boolean(
    label: 'showNumbers',
    initialValue: true,
  );

  return ClassStage(
    children: [
      const _LabelledClock('defaultStyle', style: ClockStyle.defaultStyle),
      _LabelledClock(
        'copyWith',
        style: ClockStyle.defaultStyle.copyWith(
          faceColor: faceColor,
          showNumbers: showNumbers,
        ),
      ),
    ],
  );
}

/// One clock for each [ClockFaceStyle].
@widgetbook.UseCase(name: 'Gallery', type: ClockFaceStyle)
Widget buildClockFaceStyleGallery(BuildContext context) => ClassStage(
  children: [
    for (final faceStyle in ClockFaceStyle.values)
      _LabelledClock(
        faceStyle.name,
        style: ClockStyle.defaultStyle.copyWith(faceStyle: faceStyle),
      ),
  ],
);

/// One clock for each [HandStyle].
@widgetbook.UseCase(name: 'Gallery', type: HandStyle)
Widget buildHandStyleGallery(BuildContext context) => ClassStage(
  children: [
    for (final handStyle in HandStyle.values)
      _LabelledClock(
        handStyle.name,
        style: ClockStyle.defaultStyle.copyWith(handStyle: handStyle),
      ),
  ],
);

/// A clock in the given [style], under its [label].
class _LabelledClock extends StatelessWidget {
  const new(this.label, {required this.style});

  final String label;
  final ClockStyle style;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 8,
    children: [
      Text(label),
      AnalogClock(radius: _radius, style: style),
    ],
  );
}
