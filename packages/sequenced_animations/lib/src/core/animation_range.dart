// packages/sequenced_animations/lib/src/core/animation_range.dart

import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

/// Defines a discrete segment within a sequenced animation, interpolating
/// between [begin] and [end] over [duration] using an easing [curve].
///
/// The semantic meaning of [begin] and [end] depends on the consumer
/// (for example, opacity, scale factor, or rotation angle in turns).
///
/// An optional [onEnd] callback executes whenever playback progresses forward
/// across the boundary of this range, including continuous playback or forward
/// seeks. It does not trigger when scrubbing or playing in reverse.
///
/// [duration] must be strictly greater than [Duration.zero]; consuming widgets
/// or sequence controllers assert this constraint, as Dart const constructors
/// cannot invoke getters on [Duration] at compile time.
///
/// See also:
///
///  * [TweenSequenceItem], which represents a weighted segment inside a
///    [TweenSequence].
///  * [Curve], which defines easing curves for animations.
@immutable
class AnimationRange {
  /// Creates an immutable [AnimationRange].
  ///
  /// The [duration] must be strictly greater than [Duration.zero], validated
  /// by the consuming sequence or widget.
  const AnimationRange({
    required this.begin,
    required this.end,
    required this.duration,
    this.curve = Curves.linear,
    this.onEnd,
  });

  /// The initial value of this animation segment.
  final double begin;

  /// The target value of this animation segment.
  final double end;

  /// The total time span allocated for transitioning from [begin] to [end].
  ///
  /// Must be greater than [Duration.zero].
  final Duration duration;

  /// The easing curve applied to rate-of-change adjustments over [duration].
  ///
  /// Defaults to [Curves.linear].
  final Curve curve;

  /// A callback dispatched when forward playback crosses or reaches the
  /// conclusion of this segment.
  ///
  /// Triggers on forward progress or forward seeks. Ignored on reverse motion.
  final VoidCallback? onEnd;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is AnimationRange &&
        other.begin == begin &&
        other.end == end &&
        other.duration == duration &&
        other.curve == curve &&
        other.onEnd == onEnd;
  }

  @override
  int get hashCode => Object.hash(begin, end, duration, curve, onEnd);

  @override
  String toString() {
    return 'AnimationRange('
        'begin: $begin, '
        'end: $end, '
        'duration: $duration, '
        'curve: $curve, '
        'onEnd: $onEnd)';
  }
}
