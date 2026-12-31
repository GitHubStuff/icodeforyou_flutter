// programs/test_app/lib/routing/routes/landing_route.dart
import 'dart:async' show unawaited;

import 'package:app_navigation/app_navigation.dart' show NavigationCubit;
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_bloc/flutter_bloc.dart' show BlocProvider;
import 'package:go_router/go_router.dart' show GoRoute;
import 'package:material_ui/material_ui.dart';
import 'package:test_app/navigation/menu_bar_screen.dart' show MenuBarScreen;
import 'package:test_app/navigation/navigation_chooser.dart'
    show NavigationChooser;
import 'package:test_app/routing/transitions/after_route_transition.dart'
    show AfterRouteTransition;
import 'package:test_app/routing/transitions/cross_fade_page.dart'
    show CrossFadePage;
import 'package:theme_mode_widget/theme_mode_widget.dart' show ThemeModeCubit;

/// Length of the splash-to-landing cross-fade.
const _crossFadeDuration = Duration(milliseconds: 1250);

/// The landing page, cross-faded in over the splash.
///
/// [themeModeCubit] restores the persisted theme only once that
/// cross-fade has finished, so the splash stays dark for as long as any
/// of it is visible.
GoRoute landingRoute({required ThemeModeCubit themeModeCubit}) => GoRoute(
  path: MenuBarScreen.route,
  pageBuilder: (_, state) => CrossFadePage(
    key: state.pageKey,
    transitionDuration: _crossFadeDuration,
    child: AfterRouteTransition(
      onCompleted: () => unawaited(themeModeCubit.load()),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: BlocProvider<NavigationCubit>(
          create: (_) => NavigationCubit(),
          child: const NavigationChooser(),
        ),
      ),
    ),
  ),
);
