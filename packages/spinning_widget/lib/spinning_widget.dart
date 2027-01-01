// packages/spinning_widget/lib/src/spinning_widget.dart
import 'package:flutter/widgets.dart';
import 'package:sequenced_animations/sequenced_animations.dart'
    show AnimationRange, SequencedGrow, SequencedOpacity, SequencedRotation;

/// Spins [child] into place once, over [duration], then leaves it still.
///
/// The animation starts by itself when the widget is first shown. [child]
/// makes four full turns, slowing to a stop, while it fades in from almost
/// transparent. It grows from nothing to 1.2 times its natural size, then
/// eases back to it in a single pulse. The effects keep their proportions
/// whatever [duration] is, so a longer one gives a slower spin, not more
/// turns.
///
/// Every effect has ended when [duration] is over, with [child] upright,
/// opaque and at its natural size. [onCompleted] is called then.
///
/// Changing [duration] plays the animation again from the beginning.
///
/// Growing affects painting only: the space taken in the layout is always
/// that of [child].
///
/// When the platform asks for reduced motion, [child] is shown still, and
/// [onCompleted] is still called after [duration].
final class SpinningWidget extends StatefulWidget {
  /// Creates a widget that animates [child] for [duration].
  ///
  /// [duration] must be longer than zero. This is checked when the
  /// animation starts and throws an [ArgumentError].
  const new({
    required this.child,
    required this.duration,
    this.spinCount = 6.0,
    this.onCompleted,
    super.key,
  });

  /// The widget to animate.
  final Widget child;

  /// Length of the whole animation.
  final Duration duration;

  /// Number of spins
  final double spinCount;

  /// Called once each time the animation has played to its end.
  ///
  /// Not called if the widget is removed before that.
  final VoidCallback? onCompleted;

  @override
  State<SpinningWidget> createState() => _SpinningWidgetState();
}

final class _SpinningWidgetState extends State<SpinningWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  late _SpinRanges _ranges;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      // Reduced motion must not shorten the wait for onCompleted.
      animationBehavior: AnimationBehavior.preserve,
    )..addStatusListener(_onStatusChanged);
    _play();
  }

  @override
  void didUpdateWidget(SpinningWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.duration != oldWidget.duration) _play();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _play() {
    if (widget.duration <= Duration.zero) {
      throw ArgumentError.value(
        widget.duration,
        'duration',
        'must be longer than zero',
      );
    }
    _ranges = _SpinRanges(widget.duration, spinCount: widget.spinCount);
    _controller
      ..duration = widget.duration
      ..forward(from: 0);
  }

  void _onStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed) widget.onCompleted?.call();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return widget.child;
    }

    return SequencedOpacity(
      controller: _controller,
      ranges: _ranges.fade,
      child: SequencedRotation(
        controller: _controller,
        ranges: _ranges.rotate,
        child: SequencedGrow(
          controller: _controller,
          ranges: _ranges.grow,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Full turns made in one animation.

/// Opacity at the start of the animation.
const double _startOpacity = 0.1;

/// Size at the top of the pulse, relative to the child's natural size.
const double _pulseScale = 1.2;

/// Share of the animation, in percent, spent growing to [_pulseScale].
const int _growPercent = 70;

/// The ranges of each effect. Every list adds up to exactly the total.
///
/// The curves are chosen so that nothing starts, turns round or stops
/// abruptly. The spin and the fade are single ranges that slow to a stop.
/// The two ranges of the pulse both have zero speed where they meet.
final class _SpinRanges {
  factory _SpinRanges(Duration total, {required double spinCount}) {
    final growing = total * _growPercent ~/ 100;

    return _SpinRanges._(
      fade: [
        AnimationRange(
          begin: _startOpacity,
          end: 1,
          duration: total,
          curve: Curves.easeOutSine,
        ),
      ],
      rotate: [
        AnimationRange(
          begin: 0,
          end: spinCount,
          duration: total,
          curve: Curves.easeOutSine,
        ),
      ],
      grow: [
        AnimationRange(
          begin: 0,
          end: _pulseScale,
          duration: growing,
          curve: Curves.easeInOutSine,
        ),
        AnimationRange(
          begin: _pulseScale,
          end: 1,
          duration: total - growing,
          curve: Curves.easeInOutSine,
        ),
      ],
    );
  }

  const _SpinRanges._({
    required this.fade,
    required this.rotate,
    required this.grow,
  });

  final List<AnimationRange> fade;

  final List<AnimationRange> rotate;

  final List<AnimationRange> grow;
}
