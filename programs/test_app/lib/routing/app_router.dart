// programs/test_app/lib/routing/app_router.dart
import 'package:go_router/go_router.dart' show GoRouter;
import 'package:haptic_widget/haptic_widget.dart' show HapticCubit;
import 'package:status_bar_visibility_abstract/status_bar_visibility_abstract.dart'
    show StatusBarVisibilityAbstract;
import 'package:test_app/routing/routes/crash_route.dart' show crashRoute;
import 'package:test_app/routing/routes/landing_route.dart' show landingRoute;
import 'package:test_app/routing/routes/splash_route.dart' show splashRoute;
import 'package:test_app/startup/default_splash_art.dart' show DefaultSplashArt;
import 'package:theme_mode_widget/theme_mode_widget.dart' show ThemeModeCubit;

/// Creates the app's router, which opens on the splash.
///
/// To add a screen, create its route in the `routes` folder and append it
/// to the list here.
///
/// The router holds the current location, so create it once per app and
/// keep it across rebuilds.
GoRouter createAppRouter({
  required StatusBarVisibilityAbstract statusBarVisibility,
  required ThemeModeCubit themeModeCubit,
  required HapticCubit hapticCubit,
}) => GoRouter(
  initialLocation: DefaultSplashArt.route,
  routes: [
    splashRoute(
      statusBarVisibility: statusBarVisibility,
      hapticCubit: hapticCubit,
    ),
    landingRoute(themeModeCubit: themeModeCubit),
    crashRoute,
  ],
);
