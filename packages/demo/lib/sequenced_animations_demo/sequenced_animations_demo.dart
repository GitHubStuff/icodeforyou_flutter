// packages/demo/lib/sequenced_animations_demo/sequenced_animations_demo.dart

import 'package:material_ui/material_ui.dart';
import 'package:sequenced_animations/sequenced_animations.dart'
    show
        AnimationRange,
        RangeSequenceWidget,
        SequencedGrow,
        SequencedOpacity,
        SequencedRotation;

/// A demo widget showcasing coordinated keyframe-like animations.
///
/// Coordinates the controller lifecycle and composes the animation canvas
/// with playback transport controls.
class SequencedAnimationsDemo extends StatefulWidget {
  /// Creates a demo showing coordinated sequenced animations.
  const SequencedAnimationsDemo({super.key});

  @override
  State<SequencedAnimationsDemo> createState() =>
      _SequencedAnimationsDemoState();
}

class _SequencedAnimationsDemoState extends State<SequencedAnimationsDemo>
    with SingleTickerProviderStateMixin {
  /// Opacity sequence stages totaling 3 seconds.
  static const _fadeRanges = <AnimationRange>[
    AnimationRange(begin: 0, end: 1, duration: Duration(seconds: 1)),
    AnimationRange(begin: 1, end: 0.3, duration: Duration(seconds: 1)),
    AnimationRange(begin: 0.3, end: 1, duration: Duration(seconds: 1)),
  ];

  /// Rotation sequence stages totaling 3 seconds.
  static const _rotateRanges = <AnimationRange>[
    AnimationRange(begin: 0, end: 0.5, duration: Duration(seconds: 2)),
    AnimationRange(begin: 0.5, end: 1, duration: Duration(seconds: 1)),
  ];

  /// Scale growth sequence stages totaling 3 seconds.
  static const _growRanges = <AnimationRange>[
    AnimationRange(
      begin: 0.25,
      end: 1.5,
      duration: Duration(seconds: 2),
      curve: Curves.easeOut,
    ),
    AnimationRange(
      begin: 1.5,
      end: 1,
      duration: Duration(seconds: 1),
      curve: Curves.easeIn,
    ),
  ];

  /// Controller driving all timeline intervals in sync.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: RangeSequenceWidget.totalDuration(_fadeRanges),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _play() => _controller.forward(from: 0);

  void _rewind() => _controller.reverse();

  void _pause() => _controller.stop();

  void _loop() => _controller.repeat(reverse: true);

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: Center(
          child: _SequencedLogoStage(
            controller: _controller,
            fadeRanges: _fadeRanges,
            rotateRanges: _rotateRanges,
            growRanges: _growRanges,
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(16),
        child: _TransportBar(
          onPlay: _play,
          onRewind: _rewind,
          onPause: _pause,
          onLoop: _loop,
        ),
      ),
    ],
  );
}

/// Renders the target graphic nested inside opacity, rotation, and scale
/// sequenced transitions.
class _SequencedLogoStage extends StatelessWidget {
  /// Creates an animation stage with sequenced visual transforms.
  const _SequencedLogoStage({
    required this.controller,
    required this.fadeRanges,
    required this.rotateRanges,
    required this.growRanges,
  });

  /// The animation controller driving the ranges.
  final AnimationController controller;

  /// Opacity animation keyframe intervals.
  final List<AnimationRange> fadeRanges;

  /// Rotation animation keyframe intervals.
  final List<AnimationRange> rotateRanges;

  /// Scale growth animation keyframe intervals.
  final List<AnimationRange> growRanges;

  @override
  Widget build(BuildContext context) => SequencedOpacity(
    controller: controller,
    ranges: fadeRanges,
    child: SequencedRotation(
      controller: controller,
      ranges: rotateRanges,
      child: SequencedGrow(
        controller: controller,
        ranges: growRanges,
        child: const FlutterLogo(size: 120),
      ),
    ),
  );
}

/// A transport control bar providing playback controls.
class _TransportBar extends StatelessWidget {
  /// Creates a transport bar with playback control callbacks.
  const _TransportBar({
    required this.onPlay,
    required this.onRewind,
    required this.onPause,
    required this.onLoop,
  });

  /// Invoked when playback starts from the beginning.
  final VoidCallback onPlay;

  /// Invoked when playback reverses toward the beginning.
  final VoidCallback onRewind;

  /// Invoked when playback pauses at the current position.
  final VoidCallback onPause;

  /// Invoked when playback loops indefinitely.
  final VoidCallback onLoop;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        children: [
          _TransportButton(label: 'Play', onPressed: onPlay),
          const SizedBox(width: 8),
          _TransportButton(label: 'Rewind', onPressed: onRewind),
        ],
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          _TransportButton(label: 'Pause', onPressed: onPause),
          const SizedBox(width: 8),
          _TransportButton(label: 'Loop', onPressed: onLoop),
        ],
      ),
    ],
  );
}

/// A transport control button that expands to fill its horizontal slot.
class _TransportButton extends StatelessWidget {
  /// Creates a transport control button.
  const _TransportButton({required this.label, required this.onPressed});

  /// The text label displayed inside the button.
  final String label;

  /// The callback invoked when the button is tapped.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Expanded(
    child: FilledButton(onPressed: onPressed, child: Text(label)),
  );
}
