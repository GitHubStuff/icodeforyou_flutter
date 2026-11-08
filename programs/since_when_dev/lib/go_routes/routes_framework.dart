// programs/since_when_dev/lib/go_routes/routes_framework.dart

import 'dart:async' show unawaited;

import 'package:app_navigation/app_navigation.dart'
    show NavigationCubit, ThemeChooser;
import 'package:custom_widgets/custom_widgets.dart'
    show CrashScreen, CrashScreenArgs;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart' show BlocProvider;
import 'package:go_router/go_router.dart';
import 'package:since_when_dev/main_app/configure_dependencies.dart' show getIt;
import 'package:since_when_dev/navigation/navigation_chooser.dart'
    show NavigationChooser;
import 'package:since_when_dev/splash/default_splash_art.dart'
    show DefaultSplashArt;
import 'package:splash_framework/splash_framework.dart' show SplashScreen;
import 'package:status_bar_visibility_abstract/status_bar_visibility_abstract.dart'
    show StatusBarVisibilityAbstract;

/// {@template routes_framework}
/// Central routing framework for the application.
///
/// Owns every route path exposed by the app and assembles the fully
/// configured [GoRouter] instance consumed at startup. Route path
/// constants are declared here — and only here — so that navigation
/// call sites reference a single source of truth instead of scattering
/// string literals throughout the codebase.
///
/// The individual [GoRoute] builders live in the `routes.goroute.dart`
/// part file, keeping this class focused on the public routing surface
/// while the part carries the per-route construction details.
///
/// Typical usage wires the built router into the application shell:
///
/// ```dart
/// ThemeApp(
///   routerConfig: RoutesFramework.builtRoutes(),
/// )
/// ```
/// {@endtemplate}
@Deprecated('New Routing defined')
class RoutesFramework {
  /// Route path for the application shell.
  ///
  /// Navigated to once startup work completes and the splash
  /// sequence has finished.
  static const app = '/app';

  /// Route path for the crash screen.
  ///
  /// Navigated to when an unrecoverable error is caught, with a
  /// [CrashScreenArgs] instance supplied via `state.extra` so the
  /// [CrashScreen] can render the failure details.
  static const crash = '/crash';

  /// Route path for the splash screen.
  ///
  /// The application's initial location; hosts the [SplashScreen]
  /// while startup tasks run.
  static const splash = '/splash';

  /// Builds the application's fully configured [GoRouter].
  ///
  /// The router starts at [splash] and registers the application,
  /// crash, and splash routes. Call once during startup and hand the
  /// result to the router-aware application widget.
  static GoRouter builtRoutes({required List<Future<void> Function()> tasks}) {
    return GoRouter(
      initialLocation: splash,
      routes: <RouteBase>[
        _appRoute(),
        _crashRoute(),
        _splashRoute(tasks: tasks),
      ],
    );
  }
}

/************************************************/

//+ COLLECTION OF STARTER/DEFAULT ROUTES +//

/// The route that shows the navigation shell.
///
/// [NavigationCubit] is provided here — above [ThemeChooser] and
/// therefore above both navigation screens — so selection and rail
/// visibility survive the dock↔rail swaps that rotation and window
/// resizing trigger. Which screen is shown is [NavigationChooser]'s
/// decision; this route only wires the providers around it.
GoRoute _appRoute() => GoRoute(
  path: RoutesFramework.app,
  pageBuilder: (context, state) => CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 1300),
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(
          opacity: animation.drive(CurveTween(curve: Curves.easeInOut)),
          child: child,
        ),
    child: AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light, // white status icons
      child: BlocProvider<NavigationCubit>(
        create: (_) => NavigationCubit(),
        child: ThemeChooser(chooser: (_) => const NavigationChooser()),
      ),
    ),
  ),
);

/// GoRoute entry for the terminal crash screen.
GoRoute _crashRoute() => GoRoute(
  path: RoutesFramework.crash,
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

/// Splash screens are [no] fun. They display, then transfer to the /app
/// route on success, or to the terminal /crash route with full failure
/// context on error.
GoRoute _splashRoute({required List<Future<void> Function()> tasks}) => GoRoute(
  path: RoutesFramework.splash,
  builder: (context, state) {
    return SplashScreen(
      duration: const Duration(milliseconds: 2500),
      tasks: tasks,
      onComplete: () {
        context.go(RoutesFramework.app);
        final vis = getIt<StatusBarVisibilityAbstract>();
        unawaited(
          vis.setStatusBarVisibility(isHidden: false) as Future<void>?,
        );
      },
      onError: (error, stackTrace) {
        context.go(
          RoutesFramework.crash,
          extra: CrashScreenArgs(error: error, stackTrace: stackTrace),
        );
        final vis = getIt<StatusBarVisibilityAbstract>();
        unawaited(
          vis.setStatusBarVisibility(isHidden: false) as Future<void>?,
        );
      },
      child: const DefaultSplashArt(),
    );
  },
);
