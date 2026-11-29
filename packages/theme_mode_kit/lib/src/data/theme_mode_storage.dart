// packages/theme_mode_kit/lib/src/data/theme_mode_storage.dart

import 'package:flutter/material.dart' show ThemeMode;
import 'package:pref_kit/pref_kit.dart' show StorageAbstract;
import 'package:theme_mode_kit/src/domain/theme_mode_storage_abstract.dart'
    show ThemeModeStorageAbstract;

/// Preference key. Private so no caller can come to depend on it.
const String _kThemeModeKey = 'theme_framework.theme_mode';

/// Returned by [ThemeModeStorage.read] when nothing valid is stored.
const ThemeMode _kFirstLaunchThemeMode = ThemeMode.dark;

/// A [ThemeModeStorageAbstract] backed by `shared_preferences`.
///
/// Uses [SharedPreferencesAsync], so construction is synchronous and
/// nothing has to be awaited before the storage exists.
final class ThemeModeStorage implements ThemeModeStorageAbstract {
  /// Creates a [ThemeModeStorage].
  ///
  ThemeModeStorage({required this._storage});

  /// On device storage for holding the ThemeMode.
  final StorageAbstract _storage;

  /// Returns the persisted [ThemeMode], or [ThemeMode.system] when nothing
  /// valid is stored.
  ///
  /// Decodes by [Enum.name], so reordering [ThemeMode] never corrupts a
  /// value written by an earlier build. An absent key, and a name no longer
  /// present in [ThemeMode.values], both yield the first-launch default.
  @override
  Future<ThemeMode> read() async {
    final stored = await _storage.getString(_kThemeModeKey);
    return ThemeMode.values.asNameMap()[stored] ?? _kFirstLaunchThemeMode;
  }

  /// Persists [newMode] by its [Enum.name], recoverable via [read].
  @override
  Future<void> write(ThemeMode newMode) =>
      _storage.setString(_kThemeModeKey, string: newMode.name);
}
