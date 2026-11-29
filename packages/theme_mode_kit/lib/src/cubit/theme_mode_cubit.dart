// packages/theme_mode_kit/lib/src/cubit/theme_mode_cubit.dart

import 'dart:async' show unawaited;

import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:theme_mode_kit/src/domain/theme_mode_storage_abstract.dart'
    show ThemeModeStorageAbstract;

/// Manages the application's [ThemeMode] state and persists changes to
/// storage.
///
/// Always starts as [ThemeMode.dark]. The stored theme mode is applied
/// only when [load] is called, so the caller decides when the restore
/// happens.
class ThemeModeCubit extends Cubit<ThemeMode> {
  /// Creates a [ThemeModeCubit] with the given [storage] backend.
  ///
  /// Does not touch [storage]; call [load] to restore the persisted
  /// [ThemeMode].
  ThemeModeCubit({required this.storage}) : super(ThemeMode.dark);

  /// The persistence layer used to read and write the active [ThemeMode].
  final ThemeModeStorageAbstract storage;

  /// Whether [state] already reflects a stored or user-selected mode.
  bool _isSettled = false;

  /// Restores the persisted [ThemeMode] from [storage].
  ///
  /// Does not write the restored mode back to [storage]. Does nothing
  /// if [setTheme] was called first or the cubit was closed while the
  /// read was in flight. A failed read leaves the current [state]
  /// untouched and is reported through [addError].
  Future<void> load() async {
    try {
      final mode = await storage.read();
      if (isClosed || _isSettled) return;
      _isSettled = true;
      if (mode != state) emit(mode);
    } on Object catch (error, stackTrace) {
      if (!isClosed) addError(error, stackTrace);
    }
  }

  /// Updates the current [ThemeMode] to [mode] and persists it via
  /// [storage].
  ///
  /// Does nothing if [mode] is identical to the current [state] and
  /// that state is already settled. A failed write is reported through
  /// [addError].
  void setTheme(ThemeMode mode) {
    final isUnchanged = mode == state && _isSettled;
    _isSettled = true;
    if (isUnchanged) return;
    unawaited(_persist(mode));
    if (mode != state) emit(mode);
  }

  /// Writes [mode] to [storage], reporting any failure via [addError].
  Future<void> _persist(ThemeMode mode) async {
    try {
      await storage.write(mode);
    } on Object catch (error, stackTrace) {
      if (!isClosed) addError(error, stackTrace);
    }
  }
}
