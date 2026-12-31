// programs/test_app/lib/routing/routes/splash_route.dart
import 'dart:async' show unawaited;

import 'package:crash_screen/crash_screen.dart' show CrashScreen;
import 'package:go_router/go_router.dart' show GoRoute, GoRouterHelper;
import 'package:haptic_widget/haptic_widget.dart' show HapticCubit;
import 'package:launch_splash_screen/launch_splash_screen.dart'
    show LaunchSplashScreen;
import 'package:material_ui/material_ui.dart';
import 'package:status_bar_visibility_abstract/status_bar_visibility_abstract.dart'
    show StatusBarVisibilityAbstract;
import 'package:test_app/navigation/menu_bar_screen.dart' show MenuBarScreen;
import 'package:test_app/startup/default_splash_art.dart' show DefaultSplashArt;

/// How long the splash stays visible before completing.
const _splashDuration = Duration(milliseconds: 2500);

/// Upper bound on the splash; exceeding it is reported via `onFailure`.
const _splashTimeout = Duration(seconds: 3);

/// The launch splash.
///
/// On completion it replaces itself with the landing page, and on failure
/// with the crash screen, so it never stays in the stack. Either way
/// [statusBarVisibility] shows the status bar again first.
///
/// [hapticCubit] restores the persisted haptic as the splash completes,
/// so the landing page's controls use it. That is not awaited, so a slow
/// or failed read cannot hold up navigation.
GoRoute splashRoute({
  required StatusBarVisibilityAbstract statusBarVisibility,
  required HapticCubit hapticCubit,
}) => GoRoute(
  path: DefaultSplashArt.route,
  builder: (_, _) => LaunchSplashScreen(
    splashDuration: _splashDuration,
    timeoutDuration: _splashTimeout,
    spinner: const CircularProgressIndicator(),
    onCompleted: (context) async {
      unawaited(hapticCubit.load());
      await statusBarVisibility.setStatusBarVisibility(isHidden: false);
      if (!context.mounted) {
        throw StateError('failed to reach ${MenuBarScreen.route}');
      }
      context.go(MenuBarScreen.route);
    },
    onFailure: (context, error, stackTrace) async {
      await statusBarVisibility.setStatusBarVisibility(isHidden: false);
      if (context.mounted) context.go(CrashScreen.route);
    },
    child: const DefaultSplashArt(),
  ),
);
