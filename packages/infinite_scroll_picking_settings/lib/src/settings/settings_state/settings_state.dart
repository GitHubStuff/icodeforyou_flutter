// packages/infinite_scroll_picking_settings/lib/src/settings/settings_state/settings_state.dart

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:infinite_scroll_picking_settings/src/picker_visual_settings/picker_visual_settings.dart';

part 'settings_state.freezed.dart';

/// State emitted by the settings cubit. Sealed so consumers can pattern
/// match exhaustively.
///
/// Lifecycle:
/// * [SettingsState.initial] — cubit constructed, [load] not yet called.
/// * [SettingsState.loading] — a load is in flight.
/// * [SettingsState.loaded] — the settings are in memory and ready to
///   drive the UI. The `isDirty` flag is `true` when the in-memory value
///   diverges from what's persisted. `errorMessage` is non-null when the
///   last save or clear failed: the settings and `isDirty` are kept as
///   they were, so nothing the user edited is lost and the action can be
///   retried.
/// * [SettingsState.error] — there are no settings to show; the message
///   is surfaced to the user.
///
/// After changing this file, regenerate `settings_state.freezed.dart`
/// with `build_runner`.
@freezed
sealed class SettingsState with _$SettingsState {
  const factory SettingsState.initial() = SettingsInitial;

  const factory SettingsState.loading() = SettingsLoading;

  const factory SettingsState.loaded({
    required PickerVisualSettings settings,
    @Default(false) bool isDirty,
    String? errorMessage,
  }) = SettingsLoaded;

  const factory SettingsState.error({required String message}) = SettingsError;
}
