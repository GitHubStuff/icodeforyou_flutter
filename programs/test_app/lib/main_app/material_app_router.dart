// programs/test_app/lib/main_app/material_app_router.dart
import 'package:flutter_bloc/flutter_bloc.dart'
    show BlocBuilder, BlocProvider, MultiBlocProvider;
import 'package:go_router/go_router.dart' show GoRouter;
import 'package:haptic_widget/haptic_widget.dart' show HapticCubit;
import 'package:material_ui/material_ui.dart';
import 'package:test_app/main_app/configure_dependencies.dart' show getIt;
import 'package:theme_mode_widget/theme_mode_widget.dart' show ThemeModeCubit;

/// Root widget: a [MaterialApp.router] whose [ThemeMode] follows
/// [ThemeModeCubit] and whose navigation is owned by the
/// registered [GoRouter].
///
/// Provides [ThemeModeCubit] and [HapticCubit] to every route.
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
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeModeCubit>.value(value: getIt<ThemeModeCubit>()),
        BlocProvider<HapticCubit>.value(value: getIt<HapticCubit>()),
      ],
      child: BlocBuilder<ThemeModeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp.router(
            routerConfig: getIt<GoRouter>(),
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
