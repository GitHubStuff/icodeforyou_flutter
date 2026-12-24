// packages/sequenced_animations/lib/src/core/range_sequence_widget.dart

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';
import 'package:sequenced_animations/src/core/animation_range.dart'
    show AnimationRange;

/// Base widget that drives an animatable property of [child] across an ordered
/// sequence of [ranges].
///
/// When [controller] is omitted, an internal [AnimationController] is created
/// and automatically plays from `ranges.first` to `ranges.last` once before
/// stopping. When an external [controller] is provided, playback lifecycle
/// (play, pause, reverse, repeat) is controlled by the caller. The
/// controller's normalized progress (`0.0` to `1.0`) spans the entire sequence,
/// proportionally weighted by each [AnimationRange.duration].
///
/// Each [AnimationRange.onEnd] callback executes when forward playback passes
/// the end boundary of that respective range. [onFinally] executes when the
/// driving controller reaches [AnimationStatus.completed].
///
/// ## Rebuilding with new ranges
///
/// Supplying different [ranges] on a rebuild re-times the sequence in place:
/// the controller and its playback position are kept, so a parent rebuild
/// never restarts the animation. Give the widget a new [Key] to play a new
/// sequence from the start.
///
/// ## Looping
///
/// Under [AnimationController.repeat] the controller's value never rests on
/// `1.0` and its status never becomes [AnimationStatus.completed], so the
/// last range's [AnimationRange.onEnd] and [onFinally] do not fire while
/// looping.
///
/// Subclasses provide a corresponding [State] implementation extending
/// [RangeSequenceState] and consume [RangeSequenceState.animation] in [build].
abstract class RangeSequenceWidget extends StatefulWidget {
  /// Creates a [RangeSequenceWidget].
  ///
  /// The [ranges] list must contain at least one [AnimationRange], and every
  /// [AnimationRange.duration] must be greater than [Duration.zero].
  const RangeSequenceWidget({
    required this.child,
    required this.ranges,
    this.onFinally,
    super.key,
    this.controller,
  }) : assert(ranges.length > 0, 'ranges must not be empty');

  /// The widget subtree below this animation driver.
  final Widget child;

  /// Invoked when the underlying [AnimationController] completes its sequence.
  final VoidCallback? onFinally;

  /// Ordered series of animation spans defining values, curves, and timings.
  final List<AnimationRange> ranges;

  /// Optional external controller driving this sequence's playback.
  final AnimationController? controller;

  /// Calculates the cumulative duration of all entries in [ranges].
  static Duration totalDuration(List<AnimationRange> ranges) =>
      ranges.fold(Duration.zero, (sum, range) => sum + range.duration);
}

/// Shared lifecycle and sequence orchestration state for [RangeSequenceWidget].
///
/// Manages controller allocation, sequence tween construction, boundary-based
/// [AnimationRange.onEnd] dispatching, and completion notification.
/// Subclasses implement [build] to apply [animation] to [widget.child].
abstract class RangeSequenceState<W extends RangeSequenceWidget>
    extends State<W>
    with TickerProviderStateMixin {
  AnimationController? _internalController;
  late AnimationController _controller;
  late Animation<double> _animation;
  late List<double> _boundaries;
  late double _lastValue;

  /// Sequenced animation driving linearly from `ranges.first.begin` to
  /// `ranges.last.end`.
  @protected
  Animation<double> get animation => _animation;

  /// Index of the first range whose duration is not positive, or `-1` when
  /// every duration is valid.
  int get _firstInvalidDurationIndex =>
      widget.ranges.indexWhere((range) => range.duration <= Duration.zero);

  @override
  void initState() {
    super.initState();
    _attach();
  }

  @override
  void didUpdateWidget(W oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _detach();
      _attach();
      return;
    }
    if (!listEquals(oldWidget.ranges, widget.ranges)) {
      _retime();
    }
  }

  @override
  void dispose() {
    _detach();
    super.dispose();
  }

  /// Binds to the driving controller, creating an internal one when the
  /// widget supplies none, and starts internal playback.
  void _attach() {
    final external = widget.controller;
    if (external == null) {
      final internal = AnimationController(
        vsync: this,
        duration: RangeSequenceWidget.totalDuration(widget.ranges),
      );
      _internalController = internal;
      _controller = internal;
    } else {
      _controller = external;
    }

    _configureSequence();
    _lastValue = _controller.value;

    _controller
      ..addListener(_onTick)
      ..addStatusListener(_onStatus);

    _internalController?.forward();
  }

  void _detach() {
    _controller
      ..removeListener(_onTick)
      ..removeStatusListener(_onStatus);
    _internalController?.dispose();
    _internalController = null;
  }

  /// Applies changed ranges to the controller already in use.
  ///
  /// The controller and its playback position are kept. An internal
  /// controller takes the new total duration, and one that is still playing
  /// continues from where it is at the new pace. An external controller's
  /// duration belongs to its owner and is left alone.
  void _retime() {
    _configureSequence();

    final internal = _internalController;
    if (internal == null) {
      return;
    }
    internal.duration = RangeSequenceWidget.totalDuration(widget.ranges);
    if (internal.isAnimating) {
      internal.forward();
    }
  }

  /// Builds the sequence and its range boundaries from the current ranges.
  void _configureSequence() {
    assert(
      _firstInvalidDurationIndex == -1,
      'ranges[$_firstInvalidDurationIndex].duration must be greater than '
      'Duration.zero',
    );
    _animation = _buildSequence().animate(_controller);
    _boundaries = _buildBoundaries();
  }

  TweenSequence<double> _buildSequence() => TweenSequence<double>([
    for (final range in widget.ranges)
      TweenSequenceItem<double>(
        tween: Tween<double>(
          begin: range.begin,
          end: range.end,
        ).chain(CurveTween(curve: range.curve)),
        weight: range.duration.inMicroseconds.toDouble(),
      ),
  ]);

  List<double> _buildBoundaries() {
    final total = RangeSequenceWidget.totalDuration(widget.ranges)
        .inMicroseconds;
    final boundaries = <double>[];
    var elapsed = 0;
    for (final range in widget.ranges) {
      elapsed += range.duration.inMicroseconds;
      boundaries.add(elapsed / total);
    }
    return boundaries;
  }

  void _onTick() {
    final value = _controller.value;
    if (value > _lastValue) {
      for (var i = 0; i < _boundaries.length; i++) {
        final boundary = _boundaries[i];
        if (boundary > _lastValue && boundary <= value) {
          widget.ranges[i].onEnd?.call();
        }
      }
    }
    _lastValue = value;
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      widget.onFinally?.call();
    }
  }
}
