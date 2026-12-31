// programs/test_app/lib/routing/routes/crash_route.dart
import 'package:crash_screen/crash_screen.dart'
    show CrashScreen, CrashScreenArgs;
import 'package:go_router/go_router.dart' show GoRoute;

/// The terminal crash screen.
///
/// Reads its content from a [CrashScreenArgs] passed as the route's
/// `extra`, and reports an unknown error when there is none.
final GoRoute crashRoute = GoRoute(
  path: CrashScreen.route,
  builder: (_, state) {
    final args = state.extra as CrashScreenArgs?;

    return CrashScreen(
      error: args?.error ?? 'Unknown error',
      stackTrace: args?.stackTrace,
      onResume: args?.onResume,
    );
  },
);
