// packages/infinite_scroll_picking_settings/lib/src/settings/settings_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:infinite_scroll_picking_settings/infinite_scroll_picking_settings.dart'
    show
        PickerVisualSettings,
        SettingsHolder,
        SettingsRepository,
        SettingsState;
import 'package:infinite_scroll_picking_settings/src/settings/settings_state/settings_state.dart'
    show SettingsLoaded;

/// Orchestrates the settings screen's edit-preview-save lifecycle, mediating
/// between in-memory edits, the persistence layer, and the app-wide
/// [SettingsHolder] that drives every live picker.
///
/// The cubit is constructed with the holder already seeded by the startup
/// `SettingsLoader`, so it emits `loaded(clean)` immediately — no async
/// load step on the screen. Edits during the session live only in cubit
/// state (preview); the holder is updated only when [save] succeeds.
///
/// State transitions:
/// * ctor → `loaded(holder.value, clean)`
/// * `loaded(*)` → [updateSettings] → `loaded(working, dirty)` (preview only)
/// * `loaded(dirty)` → [save] → `loaded(working, clean)`
///                              ↳ on success: holder.update(working)
///                              ↳ on failure: same state + `errorMessage`
/// * `loaded(*)` → [reset] → `loaded(defaults, dirty)` (preview only)
/// * `loaded(*)` → [clearPersisted] → `loaded(defaults, clean)`
///                                   ↳ on success: holder.update(defaults)
///                                   ↳ on failure: same state + `errorMessage`
///
/// A failed [save] or [clearPersisted] never discards the working copy:
/// the cubit stays in `loaded` with its settings and dirty flag intact,
/// so the user can retry. The next successful action or edit clears the
/// message.
///
/// The cubit doesn't know whether the [SettingsRepository] is backed by
/// `app_preferences`, Hive, a file, or a fake — DIP keeps it that way.
class SettingsCubit extends Cubit<SettingsState> {
  /// Creates a [SettingsCubit] seeded from [holder] and backed by
  /// [_repository].
  SettingsCubit({
    required SettingsHolder holder,
    required this._repository,
  }) : _holder = holder,
       super(SettingsState.loaded(settings: holder.value));

  final SettingsHolder _holder;
  final SettingsRepository _repository;

  /// Replaces the in-memory working copy and marks it dirty. Holder is
  /// **not** touched — live pickers across the app keep showing the
  /// last-saved values until [save] is called. No-op unless the cubit is
  /// in `loaded` state.
  void updateSettings(PickerVisualSettings settings) {
    final current = state;
    if (current is! SettingsLoaded) {
      assert(
        false,
        'updateSettings called from $current; expected SettingsLoaded',
      );
      return;
    }
    emit(SettingsState.loaded(settings: settings, isDirty: true));
  }

  /// Persists the current in-memory settings, then propagates them to the
  /// holder so every live picker rebuilds. Repository write happens first;
  /// on failure the holder is **not** updated and the working copy stays
  /// loaded and dirty, with `errorMessage` set. No-op unless the cubit is
  /// in `loaded` state.
  Future<void> save() async {
    final current = state;
    if (current is! SettingsLoaded) {
      assert(false, 'save called from $current; expected SettingsLoaded');
      return;
    }
    try {
      await _repository.save(current.settings);
      _holder.update(current.settings);
      _emitIfOpen(SettingsState.loaded(settings: current.settings));
    } on Exception catch (e) {
      _emitFailure('Failed to save settings: $e');
    }
  }

  /// Resets the in-memory settings to defaults and marks them dirty. Does
  /// not touch storage or the holder — the user must [save] to commit.
  void reset() {
    emit(
      const SettingsState.loaded(
        settings: PickerVisualSettings(),
        isDirty: true,
      ),
    );
  }

  /// Clears the persisted settings, resets the holder to defaults, and
  /// emits `loaded(defaults, clean)`. On failure the holder is left
  /// untouched and the working copy stays loaded as it was, with
  /// `errorMessage` set.
  Future<void> clearPersisted() async {
    try {
      await _repository.clear();
      const defaults = PickerVisualSettings();
      _holder.update(defaults);
      _emitIfOpen(const SettingsState.loaded(settings: defaults));
    } on Exception catch (e) {
      _emitFailure('Failed to clear settings: $e');
    }
  }

  /// Reports a failed repository call without losing the working copy.
  ///
  /// Reads the state as it is now, not as it was before the call, so
  /// edits made while the call was in flight survive as well. Only when
  /// there are no settings to keep does it fall back to `error`.
  void _emitFailure(String message) {
    final current = state;
    _emitIfOpen(
      current is SettingsLoaded
          ? current.copyWith(errorMessage: message)
          : SettingsState.error(message: message),
    );
  }

  /// Emits [next] only when the cubit is still open.
  void _emitIfOpen(SettingsState next) {
    if (isClosed) return;
    emit(next);
  }
}
