// packages/infinite_scroll_picking_settings/test/src/settings/settings_cubit_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:infinite_scroll_picking_settings/src/picker_visual_settings/picker_visual_settings.dart'
    show PickerVisualSettings;
import 'package:infinite_scroll_picking_settings/src/settings/settings_cubit.dart'
    show SettingsCubit;
import 'package:infinite_scroll_picking_settings/src/settings/settings_holder.dart'
    show SettingsHolder;
import 'package:infinite_scroll_picking_settings/src/settings/settings_repository.dart'
    show SettingsRepository;
import 'package:infinite_scroll_picking_settings/src/settings/settings_state/settings_state.dart'
    show SettingsError, SettingsLoaded, SettingsState;

/// Repository recording writes with switchable failure modes.
final class _FakeRepository implements SettingsRepository {
  /// Last settings received by [save]; null when never saved.
  PickerVisualSettings? saved;

  /// Number of [clear] invocations.
  int clearCalls = 0;

  /// When true, [save] throws.
  bool throwOnSave = false;

  /// When true, [clear] throws.
  bool throwOnClear = false;

  @override
  Future<PickerVisualSettings?> load() async => saved;

  @override
  Future<void> save(PickerVisualSettings settings) async {
    if (throwOnSave) throw Exception('disk full');
    saved = settings;
  }

  @override
  Future<void> clear() async {
    if (throwOnClear) throw Exception('store locked');
    clearCalls++;
    saved = null;
  }
}

/// Cubit whose state can be forced, to reach states it never enters on
/// its own.
final class _SeedableCubit extends SettingsCubit {
  _SeedableCubit({required super.holder, required super.repository});

  void seed(SettingsState state) => emit(state);
}

/// Seed value distinct from defaults so holder mutations are observable.
const _kSeed = PickerVisualSettings(startingIndex: 3);

/// Edited value distinct from both defaults and [_kSeed].
const _kEdited = PickerVisualSettings(startingIndex: 8);

void main() {
  group('SettingsCubit', () {
    late SettingsHolder holder;
    late _FakeRepository repository;
    late _SeedableCubit cubit;

    setUp(() {
      holder = SettingsHolder(_kSeed);
      repository = _FakeRepository();
      cubit = _SeedableCubit(holder: holder, repository: repository);
    });

    tearDown(() async {
      await cubit.close();
      holder.dispose();
    });

    test('constructs directly into loaded(clean) seeded from the holder', () {
      expect(
        cubit.state,
        const SettingsState.loaded(settings: _kSeed),
      );
    });

    group('updateSettings', () {
      test('replaces the working copy and marks it dirty', () {
        cubit.updateSettings(_kEdited);

        expect(
          cubit.state,
          const SettingsState.loaded(settings: _kEdited, isDirty: true),
        );
      });

      test('does not touch the holder — preview only', () {
        cubit.updateSettings(_kEdited);
        expect(holder.value, _kSeed);
      });

      test('asserts when called outside loaded state', () {
        cubit.seed(const SettingsState.error(message: 'no settings'));

        expect(
          () => cubit.updateSettings(_kEdited),
          throwsAssertionError,
        );
      });

      test('clears the message left by a failed save', () async {
        repository.throwOnSave = true;
        cubit.updateSettings(_kEdited);
        await cubit.save();
        expect((cubit.state as SettingsLoaded).errorMessage, isNotNull);

        const editedAgain = PickerVisualSettings(startingIndex: 9);
        cubit.updateSettings(editedAgain);

        expect(
          cubit.state,
          const SettingsState.loaded(settings: editedAgain, isDirty: true),
        );
      });
    });

    group('save', () {
      test('persists, propagates to the holder, and emits clean', () async {
        cubit.updateSettings(_kEdited);

        await cubit.save();

        expect(repository.saved, _kEdited);
        expect(holder.value, _kEdited);
        expect(
          cubit.state,
          const SettingsState.loaded(settings: _kEdited),
        );
      });

      // Regression: a failed save used to emit SettingsError, throwing the
      // unsaved edits away and leaving reset-to-defaults as the only exit.
      test('on failure keeps the edits loaded and dirty, reports the error, '
          'and leaves the holder untouched', () async {
        repository.throwOnSave = true;
        cubit.updateSettings(_kEdited);

        await cubit.save();

        expect(holder.value, _kSeed);
        expect(repository.saved, isNull);
        expect(
          cubit.state,
          isA<SettingsLoaded>()
              .having((state) => state.settings, 'settings', _kEdited)
              .having((state) => state.isDirty, 'isDirty', isTrue)
              .having(
                (state) => state.errorMessage,
                'errorMessage',
                allOf(
                  contains('Failed to save settings'),
                  contains('disk full'),
                ),
              ),
        );
      });

      test(
        'can be retried after a failure, which clears the message',
        () async {
          repository.throwOnSave = true;
          cubit.updateSettings(_kEdited);
          await cubit.save();

          repository.throwOnSave = false;
          await cubit.save();

          expect(repository.saved, _kEdited);
          expect(holder.value, _kEdited);
          expect(
            cubit.state,
            const SettingsState.loaded(settings: _kEdited),
          );
        },
      );

      test('asserts when called outside loaded state', () {
        cubit.seed(const SettingsState.error(message: 'no settings'));

        expect(cubit.save, throwsAssertionError);
      });
    });

    group('reset', () {
      test('emits defaults dirty without touching storage or holder', () {
        cubit.reset();

        expect(
          cubit.state,
          const SettingsState.loaded(
            settings: PickerVisualSettings(),
            isDirty: true,
          ),
        );
        expect(holder.value, _kSeed);
        expect(repository.saved, isNull);
      });
    });

    group('clearPersisted', () {
      test(
        'clears storage, resets the holder, and emits clean defaults',
        () async {
          await cubit.clearPersisted();

          expect(repository.clearCalls, 1);
          expect(holder.value, const PickerVisualSettings());
          expect(
            cubit.state,
            const SettingsState.loaded(settings: PickerVisualSettings()),
          );
        },
      );

      // Regression: a failed clear used to emit SettingsError as well.
      test('on failure keeps the unsaved edits, reports the error, and '
          'leaves the holder untouched', () async {
        repository.throwOnClear = true;
        cubit.updateSettings(_kEdited);

        await cubit.clearPersisted();

        expect(holder.value, _kSeed);
        expect(repository.clearCalls, 0);
        expect(
          cubit.state,
          isA<SettingsLoaded>()
              .having((state) => state.settings, 'settings', _kEdited)
              .having((state) => state.isDirty, 'isDirty', isTrue)
              .having(
                (state) => state.errorMessage,
                'errorMessage',
                allOf(
                  contains('Failed to clear settings'),
                  contains('store locked'),
                ),
              ),
        );
      });

      test('on failure keeps a clean state clean', () async {
        repository.throwOnClear = true;

        await cubit.clearPersisted();

        expect(
          cubit.state,
          isA<SettingsLoaded>()
              .having((state) => state.settings, 'settings', _kSeed)
              .having((state) => state.isDirty, 'isDirty', isFalse)
              .having(
                (state) => state.errorMessage,
                'errorMessage',
                contains('Failed to clear settings'),
              ),
        );
      });

      test(
        'can be retried after a failure, which clears the message',
        () async {
          repository.throwOnClear = true;
          await cubit.clearPersisted();

          repository.throwOnClear = false;
          await cubit.clearPersisted();

          expect(repository.clearCalls, 1);
          expect(holder.value, const PickerVisualSettings());
          expect(
            cubit.state,
            const SettingsState.loaded(settings: PickerVisualSettings()),
          );
        },
      );

      test('on failure with no settings loaded emits error', () async {
        repository.throwOnClear = true;
        cubit.seed(const SettingsState.error(message: 'no settings'));

        await cubit.clearPersisted();

        expect(
          cubit.state,
          isA<SettingsError>().having(
            (state) => state.message,
            'message',
            contains('Failed to clear settings'),
          ),
        );
      });

      test('recovers from the error state on success', () async {
        cubit.seed(const SettingsState.error(message: 'no settings'));

        await cubit.clearPersisted();

        expect(
          cubit.state,
          const SettingsState.loaded(settings: PickerVisualSettings()),
        );
      });
    });

    test('SettingsLoaded state exposes isDirty with a false default', () {
      const state = SettingsLoaded(settings: _kSeed);
      expect(state.isDirty, isFalse);
      expect(state.errorMessage, isNull);
    });
  });
}
