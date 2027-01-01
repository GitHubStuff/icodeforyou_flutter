// packages/app_navigation/lib/src/widgets/carousel_stack.dart
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Shows one of [children] at a time and slides sideways between them.
///
/// The direction follows [positions]. Moving to a child with a higher
/// position brings it in from the right while the old one leaves to the
/// left; moving to a lower position does the reverse. Children between the
/// two are skipped, however far apart they are. Right-to-left layouts are
/// mirrored.
///
/// Every child stays mounted, so its state survives while it is hidden.
/// Hidden children are not painted, and their animations are paused.
///
/// If [index] changes during a slide, the next slide starts from what is
/// on screen, so nothing jumps. When the platform asks for reduced motion,
/// the switch is immediate.
final class CarouselStack extends StatefulWidget {
  /// Creates a stack that shows the child at [index].
  const new({
    required this.index,
    required this.positions,
    required this.children,
    this.duration = const Duration(milliseconds: 300),
    this.curve = Curves.easeInOut,
    super.key,
  });

  /// Position in [children] of the child to show.
  final int index;

  /// Where each child's button sits, in the same order as [children].
  ///
  /// Only the relative order matters. It is separate from the order of
  /// [children] because buttons can move when the layout changes, while the
  /// children must stay put to keep their state.
  final List<int> positions;

  /// The views. Their number and order must not change.
  final List<Widget> children;

  /// Length of one slide.
  final Duration duration;

  /// Easing of one slide.
  final Curve curve;

  @override
  State<CarouselStack> createState() => _CarouselStackState();
}

/// Lays the views on screen side by side on a strip, one slot each, and
/// moves a camera along it to the slot of the current view.
final class _CarouselStackState extends State<CarouselStack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _camera;

  /// Strip slot of each view taking part in the slide, by child index.
  late Map<int, double> _slots = {widget.index: 0};

  @override
  void initState() {
    super.initState();
    _camera = AnimationController.unbounded(vsync: this);
  }

  @override
  void didUpdateWidget(CarouselStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.index == oldWidget.index) return;
    _slideTo(
      widget.index,
      isForward:
          widget.positions[widget.index] > widget.positions[oldWidget.index],
    );
  }

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  void _slideTo(int index, {required bool isForward}) {
    _slots = {
      for (final MapEntry(:key, :value) in _slots.entries)
        if (_isOnScreen(value)) key: value,
    };
    final target = _slots.putIfAbsent(
      index,
      () => isForward
          ? _slots.values.reduce(math.max) + 1
          : _slots.values.reduce(math.min) - 1,
    );
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _camera.value = target;
      return;
    }
    _camera.animateTo(target, duration: widget.duration, curve: widget.curve);
  }

  bool _isOnScreen(double slot) => (slot - _camera.value).abs() < 1;

  @override
  Widget build(BuildContext context) {
    final direction = switch (Directionality.of(context)) {
      TextDirection.ltr => 1,
      TextDirection.rtl => -1,
    };

    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          for (final (index, child) in widget.children.indexed)
            AnimatedBuilder(
              animation: _camera,
              builder: (_, child) {
                final slot = _slots[index];
                final isVisible = slot != null && _isOnScreen(slot);
                final offset = isVisible ? slot - _camera.value : 0.0;

                return Offstage(
                  offstage: !isVisible,
                  child: TickerMode(
                    enabled: isVisible,
                    child: FractionalTranslation(
                      translation: Offset(offset * direction, 0),
                      child: child,
                    ),
                  ),
                );
              },
              child: ExcludeFocus(
                excluding: index != widget.index,
                child: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: child,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
