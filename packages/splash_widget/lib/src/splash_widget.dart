// packages/splash_widget/lib/src/splash_widget.dart

import 'dart:async' show unawaited;

import 'package:flutter/widgets.dart';
import 'package:sequenced_animations/sequenced_animations.dart'
    show AnimationRange, SequencedGrow, SequencedOpacity, SequencedRotation;
import 'package:status_bar_visibility_abstract/status_bar_visibility_abstract.dart'
    show StatusBarVisibilityAbstract;

/// A splash that grows, fades in and spins [splashContent] at the center of
/// a black background, with the status bar hidden.
///
/// The three animations run concurrently, once, over [duration].
/// [onCompleted] then tells the parent that they have finished. The finished
/// splash stays on screen until the parent replaces it.
///
/// ## Status bar
///
/// The status bar is hidden through [statusBarVisibility] when the splash is
/// first inserted into the tree. The service is initialized if that has not
/// happened yet. The splash never shows the status bar again: only the
/// parent knows whether the next screen needs it.
///
/// Hiding does not delay the animations. If it fails, the service's error
/// surfaces as an uncaught asynchronous error and the splash still completes.
///
/// ## Reduced motion
///
/// When the platform asks for animations to be disabled, Flutter shortens
/// them, so [onCompleted] is invoked well before [duration] has elapsed.
class SplashWidget extends StatefulWidget {
  /// Creates a splash that starts animating as soon as it is inserted into
  /// the tree.
  ///
  /// The [duration] must be greater than [Duration.zero].
  const SplashWidget({
    required this.splashContent,
    required this.duration,
    required this.statusBarVisibility,
    required this.onCompleted,
    super.key,
  });

  /// The widget to animate, such as a logo.
  final Widget splashContent;

  /// The time all three animations take, from first frame to last.
  ///
  /// Changing it while the splash is playing re-times what remains without
  /// restarting.
  final Duration duration;

  /// The service used to hide the status bar.
  final StatusBarVisibilityAbstract statusBarVisibility;

  /// Invoked once, when the animations are complete.
  final VoidCallback onCompleted;

  @override
  State<SplashWidget> createState() => _SplashWidgetState();
}

class _SplashWidgetState extends State<SplashWidget>
    with SingleTickerProviderStateMixin {
  static const Color _black = Color(0xFF000000);

  /// Full clockwise turns. A whole number leaves the content upright.
  static const double _turns = 1000;

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    unawaited(_hideStatusBar());
    _controller.forward();
  }

  @override
  void didUpdateWidget(SplashWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _retime();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Hides the status bar, initializing the service when nothing else has.
  ///
  /// The service's result is ignored: `false` means that the platform has no
  /// status bar to hide.
  Future<void> _hideStatusBar() async {
    final statusBar = widget.statusBarVisibility;
    if (statusBar.isInitialized()) {
      await statusBar.setStatusBarVisibility(isHidden: true);
    } else {
      await statusBar.initialize(isHidden: true);
    }
  }

  /// Plays the rest of the splash at the pace of the new duration.
  void _retime() {
    _controller.duration = widget.duration;
    if (_controller.isAnimating) {
      _controller.forward();
    }
  }

  /// A single range from zero to [end] that spans the whole splash.
  List<AnimationRange> _fromZeroTo(double end) => [
    AnimationRange(begin: 0, end: end, duration: widget.duration),
  ];

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _black,
      child: Center(
        child: SequencedOpacity(
          controller: _controller,
          ranges: _fromZeroTo(1),
          onFinally: widget.onCompleted,
          child: SequencedRotation(
            controller: _controller,
            ranges: _fromZeroTo(_turns),
            child: SequencedGrow(
              controller: _controller,
              ranges: _fromZeroTo(1),
              child: widget.splashContent,
            ),
          ),
        ),
      ),
    );
  }
}
