// packages/sequenced_animations/lib/src/widgets/sequenced_grow.dart

import 'package:flutter/widgets.dart';
import 'package:sequenced_animations/src/core/range_sequence_widget.dart'
    show RangeSequenceState, RangeSequenceWidget;

/// An explicit sequence widget that animates the scale of [child] across
/// specified keyframe ranges.
///
/// [SequencedGrow] transitions [child] through a sequence of [ranges] in
/// order, utilizing a [ScaleTransition] driven by the inherited controller.
///
/// Values within each range represent uniform scale factors:
/// * `1.0` renders [child] at its original, unscaled size.
/// * `0.5` renders [child] at half its natural dimensions.
/// * `2.0` renders [child] at twice its natural dimensions.
///
/// Scaling transforms originate from [alignment] (defaults to
/// [Alignment.center]).
///
/// {@tool snippet}
/// This example pulses a container from natural size to 1.5x, then settles
/// back down to 1.0:
///
/// ```dart
/// SequencedGrow(
///   ranges: const <AnimationRange>[
///     AnimationRange(
///       begin: 1.0,
///       end: 1.5,
///       duration: Duration(milliseconds: 300),
///     ),
///     AnimationRange(
///       begin: 1.5,
///       end: 1.0,
///       duration: Duration(milliseconds: 200),
///     ),
///   ],
///   alignment: Alignment.center,
///   child: const FlutterLogo(size: 100),
/// )
/// ```
/// {@end-tool}
///
/// See also:
///
///  * [ScaleTransition], which provides the underlying scale effect.
///  * [RangeSequenceWidget], the base class orchestrating ordered animation
///    ranges and lifecycle callbacks.
class SequencedGrow extends RangeSequenceWidget {
  /// Creates a widget that scales [child] through a sequence of [ranges].
  ///
  /// The [alignment] defaults to [Alignment.center] if unspecified.
  const SequencedGrow({
    required super.child,
    required super.ranges,
    super.onFinally,
    super.key,
    super.controller,
    this.alignment = Alignment.center,
  });

  /// The alignment of the origin point about which [child] is scaled.
  ///
  /// For instance, [Alignment.center] scales outwards uniformly from the
  /// center, while [Alignment.topLeft] anchors the top-left corner and scales
  /// downwards and to the right.
  ///
  /// Defaults to [Alignment.center].
  final Alignment alignment;

  @override
  State<SequencedGrow> createState() => _SequencedGrowState();
}

class _SequencedGrowState extends RangeSequenceState<SequencedGrow> {
  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale: animation,
    alignment: widget.alignment,
    child: widget.child,
  );
}
