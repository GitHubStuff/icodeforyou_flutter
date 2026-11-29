// packages/theme_mode_kit/test/src/cubit/theme_mode_cubit_test.dart

import 'dart:async';

import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:theme_mode_kit/src/domain/theme_mode_storage_abstract.dart'
    show ThemeModeStorageAbstract;
import 'package:theme_mode_kit/theme_mode_kit.dart' show ThemeModeCubit;

/// A storage double whose read stays pending until the test resolves it,
/// and which records every write in order.
class _FakeThemeModeStorage implements ThemeModeStorageAbstract {
  final Completer<ThemeMode> _read = Completer<ThemeMode>();

  /// Number of times [read] was called.
  int readCount = 0;

  /// Every mode passed to [write], oldest first.
  final List<ThemeMode> writes = <ThemeMode>[];

  /// Resolves the pending read with [mode] and lets the cubit react.
  Future<void> completeRead(ThemeMode mode) async {
    _read.complete(mode);
    await pumpEventQueue();
  }

  @override
  Future<ThemeMode> read() {
    readCount++;
    return _read.future;
  }

  @override
  Future<void> write(ThemeMode newMode) async => writes.add(newMode);
}

void main() {
  group('ThemeModeCubit', () {
    late _FakeThemeModeStorage storage;
    late ThemeModeCubit cubit;
    late List<ThemeMode> emitted;

    setUp(() {
      storage = _FakeThemeModeStorage();
      cubit = ThemeModeCubit(storage: storage);
      emitted = <ThemeMode>[];

      final subscription = cubit.stream.listen(emitted.add);
      addTearDown(subscription.cancel);
      addTearDown(cubit.close);
    });

    group('construction', () {
      test('exposes the storage it was given', () {
        expect(cubit.storage, same(storage));
      });

      test('starts in ThemeMode.dark while the read is pending', () {
        expect(cubit.state, ThemeMode.dark);
        expect(emitted, isEmpty);
      });

      test('reads from storage exactly once', () async {
        await storage.completeRead(ThemeMode.dark);

        expect(storage.readCount, 1);
      });

      test('writes nothing while the read is pending', () {
        expect(storage.writes, isEmpty);
      });
    });

    group('restoring the stored mode', () {
      test('stays in ThemeMode.dark when dark is stored', () async {
        await storage.completeRead(ThemeMode.dark);

        expect(cubit.state, ThemeMode.dark);
        expect(emitted, isEmpty);
        expect(storage.writes, isEmpty);
      });

      for (final mode in [ThemeMode.light, ThemeMode.system]) {
        test('emits a stored $mode', () async {
          await storage.completeRead(mode);

          expect(cubit.state, mode);
          expect(emitted, [mode]);
        });

        test('writes a restored $mode back through setTheme', () async {
          await storage.completeRead(mode);

          expect(storage.writes, [mode]);
        });
      }
    });

    group('setTheme', () {
      test('does nothing when the mode is the current state', () async {
        await storage.completeRead(ThemeMode.dark);

        cubit.setTheme(ThemeMode.dark);
        await pumpEventQueue();

        expect(cubit.state, ThemeMode.dark);
        expect(emitted, isEmpty);
        expect(storage.writes, isEmpty);
      });

      for (final mode in [ThemeMode.light, ThemeMode.system]) {
        test('emits and persists a change to $mode', () async {
          await storage.completeRead(ThemeMode.dark);

          cubit.setTheme(mode);
          await pumpEventQueue();

          expect(cubit.state, mode);
          expect(emitted, [mode]);
          expect(storage.writes, [mode]);
        });
      }

      test('updates the state synchronously', () async {
        await storage.completeRead(ThemeMode.dark);

        cubit.setTheme(ThemeMode.light);

        expect(cubit.state, ThemeMode.light);
      });

      test('ignores a repeat of the mode it just changed to', () async {
        await storage.completeRead(ThemeMode.dark);

        cubit.setTheme(ThemeMode.light);
        cubit.setTheme(ThemeMode.light);
        await pumpEventQueue();

        expect(emitted, [ThemeMode.light]);
        expect(storage.writes, [ThemeMode.light]);
      });

      test('emits and persists successive changes in order', () async {
        await storage.completeRead(ThemeMode.dark);

        cubit.setTheme(ThemeMode.light);
        cubit.setTheme(ThemeMode.system);
        cubit.setTheme(ThemeMode.dark);
        await pumpEventQueue();

        const expected = [ThemeMode.light, ThemeMode.system, ThemeMode.dark];
        expect(cubit.state, ThemeMode.dark);
        expect(emitted, expected);
        expect(storage.writes, expected);
      });

      test('a change made before the read resolves is kept when the stored '
          'mode matches it', () async {
        cubit.setTheme(ThemeMode.light);
        await storage.completeRead(ThemeMode.light);

        expect(cubit.state, ThemeMode.light);
        expect(emitted, [ThemeMode.light]);
        expect(storage.writes, [ThemeMode.light]);
      });
    });
  });
}
