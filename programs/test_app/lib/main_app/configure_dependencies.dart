// programs/test_app/lib/main_app/configure_dependencies.dart
import 'package:async_storage/async_storage.dart'
    show AsyncStorage, AsyncStorageAbstract;
import 'package:get_it/get_it.dart' show GetIt;
import 'package:go_router/go_router.dart' show GoRouter;
import 'package:haptic_widget/haptic_widget.dart' show HapticCubit;
import 'package:status_bar_visibility/status_bar_visibility.dart'
    show StatusBarVisibility;
import 'package:status_bar_visibility_abstract/status_bar_visibility_abstract.dart'
    show StatusBarVisibilityAbstract;
import 'package:test_app/routing/app_router.dart' show createAppRouter;
import 'package:theme_mode_widget/theme_mode_widget.dart' show ThemeModeCubit;

/// The application's service locator.
final GetIt getIt = GetIt.instance;

/// Composition root for `test_app`.
///
/// Every service the app exposes through [GetIt] is registered here and
/// nowhere else. Registration only makes services available; any work a
/// service must do at launch is a startup action and lives with the
/// startup sequence, not here.
///
/// Pass [locator] explicitly in tests (`GetIt.asNewInstance()`) so each
/// test gets an isolated graph.
void configureDependencies({GetIt? locator}) {
  final container = locator ?? getIt;

  _registerStorage(container);
  _registerStatusBarVisibilityServices(container);
  _registerThemeCubit(container);
  _registerHapticCubit(container);
  _registerRouter(container);
}

/// The key/value persistence service.
///
/// Must be registered before any service that depends on
/// [AsyncStorageAbstract] is resolved.
void _registerStorage(GetIt container) {
  container.registerSingleton<AsyncStorageAbstract>(AsyncStorage());
}

/// Controls the visibility of the StatusBar.
void _registerStatusBarVisibilityServices(GetIt container) {
  container.registerSingleton<StatusBarVisibilityAbstract>(
    StatusBarVisibility(),
  );
}

/// The theme cubit to control or query for the active theme.
///
/// Registered lazily: the cubit is constructed on first resolve.
/// Restoring the persisted theme with `load` is a startup action and is
/// not done here.
void _registerThemeCubit(GetIt container) {
  container.registerLazySingleton<ThemeModeCubit>(
    () => ThemeModeCubit(storage: container<AsyncStorageAbstract>()),
  );
}

/// The haptic cubit to control or query for the app-wide primary haptic.
///
/// Registered lazily: the cubit is constructed on first resolve.
/// Restoring the persisted haptic with `load` is a startup action and is
/// not done here.
void _registerHapticCubit(GetIt container) {
  container.registerLazySingleton<HapticCubit>(
    () => HapticCubit(storage: container<AsyncStorageAbstract>()),
  );
}

/// The router that owns the app's navigation.
///
/// Registered lazily: the router is constructed on first resolve. It is a
/// singleton so that the current location survives theme rebuilds, and it
/// is disposed when [container] is reset.
void _registerRouter(GetIt container) {
  container.registerLazySingleton<GoRouter>(
    () => createAppRouter(
      statusBarVisibility: container<StatusBarVisibilityAbstract>(),
      themeModeCubit: container<ThemeModeCubit>(),
      hapticCubit: container<HapticCubit>(),
    ),
    dispose: (router) => router.dispose(),
  );
}
