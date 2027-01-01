// programs/widgetbook_workspace/lib/packages/sequenced_animations/range_sequence_widget.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:sequenced_animations/sequenced_animations.dart'
    show AnimationRange, RangeSequenceState, RangeSequenceWidget, SequencedGrow;
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/sequenced_animations/class_stage.dart'
    show ClassStage, FactCard;

const List<AnimationRange> _ranges = [
  AnimationRange(
    begin: 0,
    end: 120,
    duration: Duration(seconds: 1),
    curve: Curves.easeOut,
  ),
  AnimationRange(
    begin: 120,
    end: -120,
    duration: Duration(seconds: 2),
    curve: Curves.easeInOut,
  ),
  AnimationRange(begin: -120, end: 0, duration: Duration(seconds: 1)),
];

/// A [RangeSequenceWidget] of one's own, which slides its child sideways.
@widgetbook.UseCase(name: 'Custom', type: RangeSequenceWidget)
Widget buildRangeSequenceWidgetCustom(BuildContext context) => ClassStage(
  children: [
    _SequencedSlide(ranges: _ranges, child: const FlutterLogo(size: 96)),
    FactCard(
      title: 'RangeSequenceWidget',
      facts: {'totalDuration': RangeSequenceWidget.totalDuration(_ranges)},
    ),
  ],
);

/// [RangeSequenceState] supplies the animation that the custom widget's
/// state draws.
@widgetbook.UseCase(name: 'Animation Value', type: RangeSequenceState)
Widget buildRangeSequenceStateAnimationValue(BuildContext context) =>
    ClassStage(
      children: [
        _SequencedValue(ranges: _ranges, child: const Text('animation')),
      ],
    );

/// One [AnimationRange], from nothing to full size.
@widgetbook.UseCase(name: 'Interactive', type: AnimationRange)
Widget buildAnimationRangeInteractive(BuildContext context) {
  final range = AnimationRange(
    begin: context.knobs.double.slider(label: 'begin', initialValue: 0, max: 2),
    end: context.knobs.double.slider(label: 'end', initialValue: 1, max: 2),
    duration: Duration(
      milliseconds: context.knobs.int.slider(
        label: 'duration (ms)',
        initialValue: 1500,
        min: 100,
        max: 5000,
      ),
    ),
    curve: Curves.easeOut,
  );

  return ClassStage(
    children: [
      SizedBox(
        height: 200,
        child: Center(
          child: SequencedGrow(
            // A new range starts the animation again.
            key: ValueKey(range),
            ranges: [range],
            child: const FlutterLogo(size: 96),
          ),
        ),
      ),
      FactCard(
        title: 'AnimationRange',
        facts: {
          'begin': range.begin.toStringAsFixed(2),
          'end': range.end.toStringAsFixed(2),
          'duration': range.duration,
        },
      ),
    ],
  );
}

/// Moves its child by the animated number of pixels.
class _SequencedSlide extends RangeSequenceWidget {
  const new({required super.child, required super.ranges});

  @override
  State<_SequencedSlide> createState() => _SequencedSlideState();
}

class _SequencedSlideState extends RangeSequenceState<_SequencedSlide> {
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    builder: (context, child) =>
        Transform.translate(offset: Offset(animation.value, 0), child: child),
    child: widget.child,
  );
}

/// Writes the animated number below its child.
class _SequencedValue extends RangeSequenceWidget {
  const new({required super.child, required super.ranges});

  @override
  State<_SequencedValue> createState() => _SequencedValueState();
}

class _SequencedValueState extends RangeSequenceState<_SequencedValue> {
  @override
  Widget build(BuildContext context) => Column(
    children: [
      widget.child,
      AnimatedBuilder(
        animation: animation,
        builder: (context, _) => Text(
          animation.value.toStringAsFixed(1),
          style: Theme.of(context).textTheme.displaySmall,
        ),
      ),
    ],
  );
}
