// packages/animated_widgets/lib/src/animated_checkbox/src/animated_checkbox_state.dart

part of 'animated_checkbox.dart';

class _AnimatedCheckboxState extends State<AnimatedCheckbox>
    with TickerProviderStateMixin {
  AnimationController? _controller;
  CurvedAnimation? _curvedAnimation;
  late Animation<double> _animation;
  List<DissolveParticle> _particles = [];

  /// Whether the current controller is running.
  ///
  /// Derived from the controller rather than tracked in a separate flag, so
  /// it can never go stale when a running controller is replaced.
  bool get _isAnimating => _controller?.isAnimating ?? false;

  @override
  void initState() {
    super.initState();
    _validateOffsets();
    _initializeAnimation();
  }

  @override
  void didUpdateWidget(AnimatedCheckbox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_shouldReinitialize(oldWidget)) {
      _initializeAnimation();
    } else if (oldWidget.duration != widget.duration && !_isAnimating) {
      _syncDuration();
    }
  }

  @override
  void dispose() {
    _disposeAnimation();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.width,
      color: widget.background,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return CustomPaint(
            size: Size(widget.width, widget.width),
            painter: CheckmarkPainter(
              progress: _animation.value,
              strokeColor: widget.strokeColor,
              isDraw: widget.draw,
              particles: _particles,
              width: widget.width,
              startOffset: widget.startOffset,
              midOffset: widget.midOffset,
              finishOffset: widget.finishOffset,
            ),
          );
        },
      ),
    );
  }

  bool _shouldReinitialize(AnimatedCheckbox oldWidget) {
    return oldWidget.draw != widget.draw || oldWidget.curve != widget.curve;
  }

  /// Syncs the controller's duration to [AnimatedCheckbox.duration] when idle
  /// or once an in-flight animation completes.
  void _syncDuration() {
    if (_controller?.duration != widget.duration) {
      _controller?.duration = widget.duration;
    }
  }

  void _disposeAnimation() {
    _curvedAnimation?.dispose();
    _curvedAnimation = null;
    _controller?.dispose();
    _controller = null;
  }

  /// Replaces the controller and runs the animation from the start.
  ///
  /// Disposing a running controller means its completion never fires, so
  /// an interrupted animation reports nothing; only the replacement does.
  void _initializeAnimation() {
    _disposeAnimation();
    final controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    final curvedAnimation = CurvedAnimation(
      parent: controller,
      curve: widget.curve,
    );

    _controller = controller;
    _curvedAnimation = curvedAnimation;
    _animation = Tween<double>(begin: 0, end: 1).animate(curvedAnimation);

    controller.addStatusListener(_handleAnimationStatus);
    _startAnimation();
  }

  void _startAnimation() {
    if (!widget.draw) {
      _generateDissolveParticles();
    }
    _controller!.forward(from: 0);
  }

  void _generateDissolveParticles() {
    final path = CheckmarkPathBuilder(
      width: widget.width,
      startOffset: widget.startOffset,
      midOffset: widget.midOffset,
      finishOffset: widget.finishOffset,
    ).buildCheckmarkPath();
    _particles = ParticleGenerator.generateFromPath(path);
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _syncDuration();
      widget.onAnimationComplete(widget.draw);
    }
  }

  void _validateOffsets() {
    _assertOffset(widget.startOffset, 'startOffset');
    _assertOffset(widget.midOffset, 'midOffset');
    _assertOffset(widget.finishOffset, 'finishOffset');
  }

  void _assertOffset(Offset offset, String name) {
    assert(
      offset.dx >= 0.0 && offset.dx <= 1.0,
      '$name.dx must be 0.0–1.0, got: ${offset.dx}',
    );
    assert(
      offset.dy >= 0.0 && offset.dy <= 1.0,
      '$name.dy must be 0.0–1.0, got: ${offset.dy}',
    );
  }
}
