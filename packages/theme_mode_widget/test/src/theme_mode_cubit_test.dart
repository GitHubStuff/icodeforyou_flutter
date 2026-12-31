// packages/theme_mode_widget/test/src/theme_mode_cubit_test.dart

import 'dart:async' show Completer;

import 'package:async_storage/async_storage.dart' show AsyncStorageAbstract;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:theme_mode_widget/src/theme_mode_cubit.dart'
    show ThemeModeCubit;

const _key = 'ThemeMode.cubit.storage.key';

/// Keeps values in memory, and holds every call until [gate] completes.
final class _AsyncStorageMock implements AsyncStorageAbstract {
  final Map<String, String> values = {};

  Completer<void>? gate;

  @override
  Future<String?> getString(String key) async {
    await gate?.future;
    return values[key];
  }

  @override
  Future<void> setString(String key, {required String value}) async {
    await gate?.future;
    values[key] = value;
  }

  @override
  Future<void> clear(String key) async {
    await gate?.future;
    values.remove(key);
  }
}

void main() {
  late _AsyncStorageMock storage;
  late ThemeModeCubit cubit;

  setUp(() {
    storage = _AsyncStorageMock();
    cubit = ThemeModeCubit(storage: storage);
  });

  tearDown(() => cubit.close());

  group('ThemeModeCubit', () {
    test('starts dark, whatever is stored', () {
      storage.values[_key] = ThemeMode.light.name;

      expect(cubit.state, ThemeMode.dark);
    });

    group('load', () {
      for (final themeMode in ThemeMode.values) {
        test('emits the stored ${themeMode.name} mode', () async {
          storage.values[_key] = themeMode.name;

          await cubit.load();

          expect(cubit.state, themeMode);
        });
      }

      test('emits system when nothing is stored', () async {
        await cubit.load();

        expect(cubit.state, ThemeMode.system);
      });

      test('emits system when the stored name is unknown', () async {
        storage.values[_key] = 'sepia';

        await cubit.load();

        expect(cubit.state, ThemeMode.system);
      });

      test('emits nothing when closed during the read', () async {
        final gate = storage.gate = Completer<void>();
        storage.values[_key] = ThemeMode.light.name;

        final load = cubit.load();
        await cubit.close();
        gate.complete();
        await load;

        expect(cubit.state, ThemeMode.dark);
      });
    });

    group('setTheme', () {
      for (final themeMode in ThemeMode.values) {
        test('persists and emits ${themeMode.name}', () async {
          await cubit.setTheme(themeMode);

          expect(storage.values, {_key: themeMode.name});
          expect(cubit.state, themeMode);
        });
      }

      test('emits only after the write completes', () async {
        final gate = storage.gate = Completer<void>();

        final setTheme = cubit.setTheme(ThemeMode.light);
        await pumpEventQueue();
        expect(cubit.state, ThemeMode.dark);

        gate.complete();
        await setTheme;
        expect(cubit.state, ThemeMode.light);
      });

      test('persists but emits nothing when closed during the write', () async {
        final gate = storage.gate = Completer<void>();

        final setTheme = cubit.setTheme(ThemeMode.light);
        await cubit.close();
        gate.complete();
        await setTheme;

        expect(storage.values, {_key: ThemeMode.light.name});
        expect(cubit.state, ThemeMode.dark);
      });
    });

    test('a new cubit loads the mode a previous one persisted', () async {
      await cubit.setTheme(ThemeMode.light);
      final next = ThemeModeCubit(storage: storage);
      addTearDown(next.close);

      await next.load();

      expect(next.state, ThemeMode.light);
    });
  });
}
