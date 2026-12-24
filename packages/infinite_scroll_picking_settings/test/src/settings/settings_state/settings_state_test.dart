// packages/infinite_scroll_picking_settings/test/src/settings/settings_state/settings_state_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:infinite_scroll_picking_settings/src/picker_visual_settings/picker_visual_settings.dart'
    show PickerVisualSettings;
import 'package:infinite_scroll_picking_settings/src/settings/settings_state/settings_state.dart'
    show
        SettingsError,
        SettingsInitial,
        SettingsLoaded,
        SettingsLoading,
        SettingsState;

/// Names each sealed case through an exhaustive switch — the compiler
/// enforces that no case is forgotten here.
String _describe(SettingsState state) => switch (state) {
  SettingsInitial() => 'initial',
  SettingsLoading() => 'loading',
  SettingsLoaded(:final isDirty) => 'loaded(dirty: $isDirty)',
  SettingsError(:final message) => 'error($message)',
};

void main() {
  group('SettingsState', () {
    test('initial and loading construct and compare by value', () {
      expect(const SettingsState.initial(), const SettingsInitial());
      expect(const SettingsState.loading(), const SettingsLoading());
      expect(
        const SettingsState.initial(),
        isNot(equals(const SettingsState.loading())),
      );
    });

    test('loaded carries settings and defaults isDirty to false', () {
      const state = SettingsState.loaded(settings: PickerVisualSettings());
      expect(state, isA<SettingsLoaded>());
      const loaded = state as SettingsLoaded;
      expect(loaded.settings, const PickerVisualSettings());
      expect(loaded.isDirty, isFalse);
      expect(loaded.errorMessage, isNull);
    });

    test('loaded can carry the message of a failed save or clear', () {
      const failed = SettingsState.loaded(
        settings: PickerVisualSettings(),
        isDirty: true,
        errorMessage: 'disk full',
      );
      const loaded = failed as SettingsLoaded;

      expect(loaded.errorMessage, 'disk full');
      expect(loaded.isDirty, isTrue);
      expect(
        failed,
        isNot(
          equals(
            const SettingsState.loaded(
              settings: PickerVisualSettings(),
              isDirty: true,
            ),
          ),
        ),
      );
    });

    test('copyWith adds a message and keeps settings and isDirty', () {
      const dirty = SettingsLoaded(
        settings: PickerVisualSettings(startingIndex: 4),
        isDirty: true,
      );

      expect(
        dirty.copyWith(errorMessage: 'disk full'),
        const SettingsState.loaded(
          settings: PickerVisualSettings(startingIndex: 4),
          isDirty: true,
          errorMessage: 'disk full',
        ),
      );
    });

    test('loaded equality covers both settings and isDirty', () {
      const clean = SettingsState.loaded(settings: PickerVisualSettings());
      const dirty = SettingsState.loaded(
        settings: PickerVisualSettings(),
        isDirty: true,
      );
      expect(
        clean,
        const SettingsState.loaded(settings: PickerVisualSettings()),
      );
      expect(clean, isNot(equals(dirty)));
    });

    test('error carries its message', () {
      const state = SettingsState.error(message: 'boom');
      expect(state, isA<SettingsError>());
      expect((state as SettingsError).message, 'boom');
      expect(state, const SettingsState.error(message: 'boom'));
    });

    test('the sealed hierarchy is exhaustively matchable', () {
      expect(_describe(const SettingsState.initial()), 'initial');
      expect(_describe(const SettingsState.loading()), 'loading');
      expect(
        _describe(
          const SettingsState.loaded(
            settings: PickerVisualSettings(),
            isDirty: true,
          ),
        ),
        'loaded(dirty: true)',
      );
      expect(
        _describe(const SettingsState.error(message: 'x')),
        'error(x)',
      );
    });
  });
}
