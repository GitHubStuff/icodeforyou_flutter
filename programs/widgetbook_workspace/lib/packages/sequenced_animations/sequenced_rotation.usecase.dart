// programs/widgetbook_workspace/lib/packages/sequenced_animations/sequenced_rotation.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:sequenced_animations/sequenced_animations.dart'
    show AnimationRange, SequencedRotation;
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/sequenced_animations/sequence_stage.dart'
    show SequenceSample, SequenceStage;

/// [SequencedRotation] through two ranges: to the number of turns set by a
/// knob, and back.
@widgetbook.UseCase(name: 'Interactive', type: SequencedRotation)
Widget buildSequencedRotationInteractive(BuildContext context) {
  final turningPoint = context.knobs.double.slider(
    label: 'Turning point (turns)',
    initialValue: 1,
    min: -2,
    max: 2,
    divisions: 16,
  );
  final milliseconds = context.knobs.int.slider(
    label: 'Duration of each range (ms)',
    initialValue: 1000,
    min: 100,
    max: 3000,
  );
  final duration = Duration(milliseconds: milliseconds);

  return SequenceStage(
    builder: (replayKey, onEvent) => SequencedRotation(
      key: replayKey,
      ranges: [
        AnimationRange(
          begin: 0,
          end: turningPoint,
          duration: duration,
          curve: Curves.easeOut,
          onEnd: () => onEvent('first onEnd'),
        ),
        AnimationRange(
          begin: turningPoint,
          end: 0,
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

/// [SequencedRotation] about three different points of the child.
@widgetbook.UseCase(name: 'Alignment', type: SequencedRotation)
Widget buildSequencedRotationAlignment(BuildContext context) {
  final alignment = context.knobs.object.dropdown<Alignment>(
    label: 'Alignment',
    options: const [Alignment.center, Alignment.topLeft, Alignment.bottomRight],
    initialOption: Alignment.topLeft,
    labelBuilder: (alignment) => '$alignment',
  );

  return SequenceStage(
    builder: (replayKey, onEvent) => SequencedRotation(
      key: replayKey,
      alignment: alignment,
      ranges: const [
        AnimationRange(begin: 0, end: 1, duration: Duration(seconds: 2)),
      ],
      onFinally: () => onEvent('onFinally'),
      child: const SequenceSample(),
    ),
  );
}
