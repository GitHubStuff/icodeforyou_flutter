// programs/test_app/lib/routing/transitions/after_route_transition.dart
import 'package:material_ui/material_ui.dart';

/// Calls [onCompleted] once, when the enclosing route's entrance
/// transition has finished.
///
/// Works with any transition, because it only listens to the route's
/// animation and draws nothing itself.
final class AfterRouteTransition extends StatefulWidget {
  /// Creates a listener for the entrance of the route that shows [child].
  const new({required this.onCompleted, required this.child, super.key});

  /// Invoked a single time after the entrance transition completes.
  final VoidCallback onCompleted;

  /// The route's content.
  final Widget child;

  @override
  State<AfterRouteTransition> createState() => _AfterRouteTransitionState();
}

final class _AfterRouteTransitionState extends State<AfterRouteTransition> {
  Animation<double>? _animation;
  bool _hasCompleted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animation = ModalRoute.of(context)?.animation;
    if (identical(animation, _animation)) return;
    _animation?.removeStatusListener(_onStatusChanged);
    _animation = animation;
    if (animation == null) return;
    animation.addStatusListener(_onStatusChanged);
    _onStatusChanged(animation.status);
  }

  @override
  void dispose() {
    _animation?.removeStatusListener(_onStatusChanged);
    super.dispose();
  }

  void _onStatusChanged(AnimationStatus status) {
    if (_hasCompleted || status != AnimationStatus.completed) return;
    _hasCompleted = true;
    _animation?.removeStatusListener(_onStatusChanged);
    widget.onCompleted();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
