// packages/theme_mode_widget/lib/src/theme_mode_cubit.dart
import 'package:async_storage/async_storage.dart' show AsyncStorageAbstract;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

// Storage key under which the selected theme mode's name is persisted.
const String _key = 'ThemeMode.cubit.storage.key';

/// Holds the app's current [ThemeMode] and persists the user's choice
/// through an [AsyncStorageAbstract].
///
/// The cubit starts in [ThemeMode.dark]; call [load] to replace that
/// seed with the persisted choice.
///
/// Declared `final`: it cannot be extended or implemented outside
/// this library, so its behavior cannot be overridden.
final class ThemeModeCubit extends Cubit<ThemeMode> {
  /// Creates a cubit seeded with [ThemeMode.dark].
  ///
  /// The `storage` argument is where the selected mode is read from
  /// and written to.
  ThemeModeCubit({required this._storage}) : super(.dark);

  final AsyncStorageAbstract _storage;

  /// Reads the persisted [ThemeMode] and emits it.
  ///
  /// Emits [ThemeMode.system] when nothing is stored or the stored
  /// name matches no [ThemeMode]. Emits nothing if the cubit was
  /// closed while the read was in flight.
  Future<void> load() async {
    final themeModeString = await _storage.getString(_key);
    if (isClosed) return;
    final themeMode =
        ThemeMode.values.asNameMap()[themeModeString] ?? ThemeMode.system;
    emit(themeMode);
  }

  /// Persists [themeMode], then emits it.
  ///
  /// The new state is emitted only after the write completes. Emits
  /// nothing if the cubit was closed while the write was in flight.
  Future<void> setTheme(ThemeMode themeMode) async {
    await _storage.setString(_key, value: themeMode.name);
    if (isClosed) return;
    emit(themeMode);
  }
}
