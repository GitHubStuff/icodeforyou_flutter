// programs/widgetbook_workspace/lib/packages/sequenced_animations/sequenced_grow.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:sequenced_animations/sequenced_animations.dart'
    show AnimationRange, SequencedGrow;
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/sequenced_animations/sequence_stage.dart'
    show SequenceSample, SequenceStage;

/// [SequencedGrow] through two ranges: to the scale set by a knob, and back.
@widgetbook.UseCase(name: 'Interactive', type: SequencedGrow)
Widget buildSequencedGrowInteractive(BuildContext context) {
  final turningPoint = context.knobs.double.slider(
    label: 'Turning point (scale)',
    initialValue: 1.5,
    min: 0,
    max: 2,
    divisions: 20,
  );
  final milliseconds = context.knobs.int.slider(
    label: 'Duration of each range (ms)',
    initialValue: 1000,
    min: 100,
    max: 3000,
  );
  final duration = Duration(milliseconds: milliseconds);

  return SequenceStage(
    builder: (replayKey, onEvent) => SequencedGrow(
      key: replayKey,
      ranges: [
        AnimationRange(
          begin: 1,
          end: turningPoint,
          duration: duration,
          curve: Curves.easeOut,
          onEnd: () => onEvent('first onEnd'),
        ),
        AnimationRange(
          begin: turningPoint,
          end: 1,
          duration: duration,
          curve: Curves.easeIn,
          onEnd: () => onEvent('second onEnd'),
        ),
      ],
      onFinally: () => onEvent('onFinally'),
      child: const SequenceSample(),
    ),
  );
}

/// [SequencedGrow] about three different points of the child.
@widgetbook.UseCase(name: 'Alignment', type: SequencedGrow)
Widget buildSequencedGrowAlignment(BuildContext context) {
  final alignment = context.knobs.object.dropdown<Alignment>(
    label: 'Alignment',
    options: const [Alignment.center, Alignment.topLeft, Alignment.bottomRight],
    initialOption: Alignment.topLeft,
    labelBuilder: (alignment) => '$alignment',
  );

  return SequenceStage(
    builder: (replayKey, onEvent) => SequencedGrow(
      key: replayKey,
      alignment: alignment,
      ranges: const [
        AnimationRange(begin: 0.25, end: 1, duration: Duration(seconds: 2)),
      ],
      onFinally: () => onEvent('onFinally'),
      child: const SequenceSample(),
    ),
  );
}
