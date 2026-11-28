// programs/since_when_dev/lib/main_app/material_app_router.dart
import 'dart:async';

import 'package:app_navigation/app_navigation.dart' show NavigationCubit;
import 'package:custom_widgets/custom_widgets.dart'
    show CrashScreen, CrashScreenArgs;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:launch_splash_screen/launch_splash_screen.dart'
    show LaunchSplashScreen;
import 'package:since_when_dev/home/home_screen.dart' show HomeScreen;
import 'package:since_when_dev/main_app/configure_dependencies.dart' show getIt;
import 'package:since_when_dev/menu_bar/menu_bar_screen.dart'
    show MenuBarScreen;
import 'package:since_when_dev/navigation/navigation_chooser.dart'
    show NavigationChooser;
import 'package:since_when_dev/splash/default_splash_art.dart'
    show DefaultSplashArt;
import 'package:splash_framework/splash_framework.dart' show SplashScreen;
import 'package:status_bar_visibility_abstract/status_bar_visibility_abstract.dart'
    show StatusBarVisibilityAbstract;
import 'package:theme_mode_kit/theme_mode_kit.dart' show ThemeModeCubit;

/// Upper bound on the splash; exceeding it is reported via `onFailure`.
const _splashTimeout = Duration(seconds: 3);

/// Length of the splash-to-home cross-fade.
const _crossFadeDuration = Duration(milliseconds: 1250);

/// How long the splash stays visible before completing.
const _splashDuration = Duration(milliseconds: 2500);

/// Root widget: a [MaterialApp.router] whose [ThemeMode] follows
/// [ThemeModeCubit] and whose navigation is owned by [_router].
class MaterialAppRouter extends StatelessWidget {
  /// Creates the root widget.
  const MaterialAppRouter({
    this.theme,
    this.darkTheme,
    this.highContrastDarkTheme,
    this.highContrastTheme,
    super.key,
  });

  /// The light theme. Defaults to a plain [Brightness.light] theme.
  final ThemeData? theme;

  /// The dark theme. Defaults to a [Brightness.dark] theme with a black
  /// scaffold background.
  final ThemeData? darkTheme;

  /// The theme used when the platform requests high contrast in light mode.
  ///
  /// When null, [MaterialApp] falls back to [theme].
  final ThemeData? highContrastTheme;

  /// The theme used when the platform requests high contrast in dark mode.
  ///
  /// When null, [MaterialApp] falls back to [darkTheme].
  final ThemeData? highContrastDarkTheme;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ThemeModeCubit>.value(
      value: getIt<ThemeModeCubit>(),
      child: BlocBuilder<ThemeModeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp.router(
            routerConfig: _router,
            themeMode: themeMode,
            debugShowCheckedModeBanner: false,
            theme: theme ?? ThemeData(brightness: Brightness.light),
            darkTheme:
                darkTheme ??
                ThemeData(
                  brightness: Brightness.dark,
                  scaffoldBackgroundColor: Colors.black,
                ),
            highContrastTheme: highContrastTheme,
            highContrastDarkTheme: highContrastDarkTheme,
          );
        },
      ),
    );
  }
}

/// Route table. Created once so [MaterialApp.router] keeps the same
/// [GoRouter] across theme rebuilds.
final GoRouter _router = GoRouter(
  initialLocation: SplashScreen.route,
  routes: [
    _splashRoute,
    _landingPageRoute(
      BlocProvider<NavigationCubit>(
        create: (_) => NavigationCubit(),
        child: const NavigationChooser(),
      ),
    ),
    _crashRoute,
  ],
);

/// GoRoute entry for the terminal crash screen.
GoRoute _crashRoute = GoRoute(
  path: CrashScreen.route,
  builder: (context, state) {
    final args = state.extra as CrashScreenArgs?;

    return CrashScreen(
      error: args?.error ?? 'Unknown error',
      stackTrace: args?.stackTrace,
      resumePath: args?.resumePath,
      onReport: null,
    );
  },
);

GoRoute _landingPageRoute(Widget landingPage) => GoRoute(
  path: MenuBarScreen.route,
  pageBuilder: (_, state) => CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: _crossFadeDuration,
    transitionsBuilder: (_, animation, _, child) => FadeTransition(
      opacity: animation.drive(CurveTween(curve: Curves.easeInOut)),
      child: child,
    ),
    child: AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: landingPage,
    ),
  ),
);

/// Launch splash. On completion it replaces itself with [HomeScreen] via
/// `context.go`, leaving [HomeScreen] as the sole root of the stack.
/// Failure handling is not yet wired; failures are only logged.
final GoRoute _splashRoute = GoRoute(
  path: SplashScreen.route,
  builder: (_, _) => LaunchSplashScreen(
    splashDuration: _splashDuration,
    timeoutDuration: _splashTimeout,
    spinner: const CircularProgressIndicator(),
    onCompleted: (context) async {
      await _showStatusBarAfterSplashScreen();
      if (context.mounted) {
        context.go(MenuBarScreen.route);
      } else {
        throw StateError('failed to reach ${MenuBarScreen.route}');
      }
    },
    onFailure: (context, error, stackTrace) async {
      await _showStatusBarAfterSplashScreen();
    },
    child: const DefaultSplashArt(),
  ),
);

/// If the splash screen completes, or errors out, restore the status bar
Future<void> _showStatusBarAfterSplashScreen() async {
  await getIt<StatusBarVisibilityAbstract>().setStatusBarVisibility(
    isHidden: false,
  );
}
