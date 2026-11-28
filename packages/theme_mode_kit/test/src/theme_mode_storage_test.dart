// packages/theme_mode_kit/test/src/theme_mode_storage_test.dart

import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:pref_kit/pref_kit.dart' show InMemoryStorage;
import 'package:theme_mode_kit/theme_mode_kit.dart' show ThemeModeStorage;

/// The preference key [ThemeModeStorage] persists under.
///
/// Duplicated here on purpose: the key is part of the on-device contract.
/// Renaming it in lib orphans every value already stored by an earlier
/// build, so that change must fail a test.
const String _kThemeModeKey = 'theme_framework.theme_mode';

void main() {
  group('ThemeModeStorage', () {
    late InMemoryStorage storage;
    late ThemeModeStorage themeModeStorage;

    setUp(() async {
      storage = InMemoryStorage();
      await storage.initialize();
      themeModeStorage = ThemeModeStorage(storage: storage);
    });

    group('read', () {
      test('returns ThemeMode.dark when nothing is stored', () async {
        expect(await themeModeStorage.read(), ThemeMode.dark);
      });

      test(
        'returns ThemeMode.dark when the stored name is not a ThemeMode',
        () async {
          await storage.setString(_kThemeModeKey, string: 'sepia');

          expect(await themeModeStorage.read(), ThemeMode.dark);
        },
      );

      test('returns ThemeMode.dark when the stored name is empty', () async {
        await storage.setString(_kThemeModeKey, string: '');

        expect(await themeModeStorage.read(), ThemeMode.dark);
      });

      for (final mode in ThemeMode.values) {
        test('decodes a stored "${mode.name}" to $mode', () async {
          await storage.setString(_kThemeModeKey, string: mode.name);

          expect(await themeModeStorage.read(), mode);
        });
      }
    });

    group('write', () {
      for (final mode in ThemeMode.values) {
        test('persists $mode by its name under the preference key', () async {
          await themeModeStorage.write(mode);

          expect(await storage.getString(_kThemeModeKey), mode.name);
        });
      }

      test('replaces the previously persisted mode', () async {
        await themeModeStorage.write(ThemeMode.light);
        await themeModeStorage.write(ThemeMode.system);

        expect(await storage.getString(_kThemeModeKey), ThemeMode.system.name);
      });
    });

    group('write then read', () {
      for (final mode in ThemeMode.values) {
        test('round-trips $mode', () async {
          await themeModeStorage.write(mode);

          expect(await themeModeStorage.read(), mode);
        });
      }
    });

    test(
      'separate objects over the same storage share the persisted mode',
      () async {
        await themeModeStorage.write(ThemeMode.light);

        final reopened = ThemeModeStorage(storage: storage);

        expect(await reopened.read(), ThemeMode.light);
      },
    );
  });
}
