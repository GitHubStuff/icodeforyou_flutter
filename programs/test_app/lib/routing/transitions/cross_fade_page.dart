// programs/test_app/lib/routing/transitions/cross_fade_page.dart
import 'package:go_router/go_router.dart' show CustomTransitionPage;
import 'package:material_ui/material_ui.dart';

/// A page that fades in over the route it replaces.
final class CrossFadePage extends CustomTransitionPage<void> {
  /// Creates a page that shows [child], faded in over
  /// [transitionDuration].
  const new({
    required super.child,
    required super.transitionDuration,
    super.key,
  }) : super(transitionsBuilder: _fadeIn);

  static Widget _fadeIn(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(
      opacity: animation.drive(CurveTween(curve: Curves.easeInOut)),
      child: child,
    );
  }
}
