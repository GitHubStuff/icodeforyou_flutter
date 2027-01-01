// programs/widgetbook_workspace/lib/packages/sequenced_animations/sequenced_opacity.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:sequenced_animations/sequenced_animations.dart'
    show AnimationRange, SequencedOpacity;
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/sequenced_animations/sequence_stage.dart'
    show SequenceSample, SequenceStage;

/// [SequencedOpacity] through two ranges: to the opacity set by a
/// knob, and back.
@widgetbook.UseCase(name: 'Interactive', type: SequencedOpacity)
Widget buildSequencedOpacityInteractive(BuildContext context) {
  final turningPoint = context.knobs.double.slider(
    label: 'Turning point (opacity)',
    initialValue: 0,
    min: 0,
    max: 1,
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
    builder: (replayKey, onEvent) => SequencedOpacity(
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

/// [SequencedOpacity] driven by a slider through an external controller.
///
/// Only moving forward past the end of a range calls its `onEnd`.
@widgetbook.UseCase(name: 'External Controller', type: SequencedOpacity)
Widget buildSequencedOpacityExternalController(BuildContext context) =>
    SequenceStage(
      builder: (replayKey, onEvent) =>
          _ScrubbedOpacity(key: replayKey, onEvent: onEvent),
    );

/// Owns the controller and the slider that sets its value.
class _ScrubbedOpacity extends StatefulWidget {
  const new({required this.onEvent, super.key});

  final ValueChanged<String> onEvent;

  @override
  State<_ScrubbedOpacity> createState() => _ScrubbedOpacityState();
}

class _ScrubbedOpacityState extends State<_ScrubbedOpacity>
    with SingleTickerProviderStateMixin {
  static const Duration _rangeDuration = Duration(seconds: 1);

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      SequencedOpacity(
        controller: _controller,
        ranges: [
          AnimationRange(
            begin: 1,
            end: 0,
            duration: _rangeDuration,
            onEnd: () => widget.onEvent('first onEnd'),
          ),
          AnimationRange(
            begin: 0,
            end: 1,
            duration: _rangeDuration,
            onEnd: () => widget.onEvent('second onEnd'),
          ),
        ],
        child: const SequenceSample(),
      ),
      AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => Slider(
          value: _controller.value,
          onChanged: (value) => _controller.value = value,
        ),
      ),
    ],
  );
}
