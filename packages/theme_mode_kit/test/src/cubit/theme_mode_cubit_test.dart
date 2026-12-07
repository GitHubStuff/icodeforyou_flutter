// packages/theme_mode_kit/test/src/cubit/theme_mode_cubit_test.dart

import 'dart:async';

import 'package:custom_errors/custom_errors.dart' show ThemeStorageException;
import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_bloc/flutter_bloc.dart'
    show Bloc, BlocBase, BlocObserver;
import 'package:flutter_test/flutter_test.dart';
import 'package:theme_mode_kit/src/domain/theme_mode_storage_abstract.dart'
    show ThemeModeStorageAbstract;
import 'package:theme_mode_kit/theme_mode_kit.dart' show ThemeModeCubit;

/// A storage double whose reads stay pending until the test resolves them,
/// which records every write in order, and whose writes can be made to fail.
class _FakeThemeModeStorage implements ThemeModeStorageAbstract {
  /// The read most recently handed out by [read].
  late Completer<ThemeMode> _read;

  /// Number of times [read] was called.
  int readCount = 0;

  /// Every mode successfully passed to [write], oldest first.
  final List<ThemeMode> writes = <ThemeMode>[];

  /// When set, every [write] fails with this error instead of recording.
  ThemeStorageException? writeError;

  /// Resolves the most recent pending read with [mode].
  void completeRead(ThemeMode mode) => _read.complete(mode);

  /// Fails the most recent pending read with [error].
  void failRead(ThemeStorageException error) => _read.completeError(error);

  @override
  Future<ThemeMode> read() {
    readCount++;
    _read = Completer<ThemeMode>();
    return _read.future;
  }

  @override
  Future<void> write(ThemeMode newMode) async {
    final error = writeError;
    if (error != null) {
      throw error;
    }
    writes.add(newMode);
  }
}

/// Records every error a bloc reports through `addError`.
class _RecordingObserver extends BlocObserver {
  /// Every reported error, oldest first.
  final List<Object> errors = <Object>[];

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    errors.add(error);
    super.onError(bloc, error, stackTrace);
  }
}

void main() {
  group('ThemeModeCubit', () {
    late _FakeThemeModeStorage storage;
    late _RecordingObserver observer;
    late ThemeModeCubit cubit;
    late List<ThemeMode> emitted;

    setUp(() {
      // The observer must be installed before the cubit is created: a bloc
      // captures the ambient observer at construction.
      final previousObserver = Bloc.observer;
      observer = _RecordingObserver();
      Bloc.observer = observer;
      addTearDown(() => Bloc.observer = previousObserver);

      storage = _FakeThemeModeStorage();
      cubit = ThemeModeCubit(storage: storage);
      emitted = <ThemeMode>[];

      final subscription = cubit.stream.listen(emitted.add);
      addTearDown(subscription.cancel);
      addTearDown(cubit.close);
    });

    /// Runs [ThemeModeCubit.load] against a storage that holds [stored] and
    /// lets the resulting emission, if any, reach the listener.
    Future<void> loadStored(ThemeMode stored) async {
      final loading = cubit.load();
      storage.completeRead(stored);
      await loading;
      await pumpEventQueue();
    }

    group('construction', () {
      test('exposes the storage it was given', () {
        expect(cubit.storage, same(storage));
      });

      test('starts in ThemeMode.dark', () {
        expect(cubit.state, ThemeMode.dark);
        expect(emitted, isEmpty);
      });

      test('does not read from storage', () async {
        await pumpEventQueue();

        expect(storage.readCount, 0);
      });

      test('does not write to storage', () async {
        await pumpEventQueue();

        expect(storage.writes, isEmpty);
      });
    });

    group('load', () {
      test('reads from storage exactly once', () async {
        await loadStored(ThemeMode.dark);

        expect(storage.readCount, 1);
      });

      test('stays in ThemeMode.dark while the read is pending', () async {
        final loading = cubit.load();
        await pumpEventQueue();

        expect(cubit.state, ThemeMode.dark);
        expect(emitted, isEmpty);
        expect(storage.writes, isEmpty);

        storage.completeRead(ThemeMode.dark);
        await loading;
      });

      test('stays in ThemeMode.dark when dark is stored', () async {
        await loadStored(ThemeMode.dark);

        expect(cubit.state, ThemeMode.dark);
        expect(emitted, isEmpty);
        expect(storage.writes, isEmpty);
      });

      for (final mode in [ThemeMode.light, ThemeMode.system]) {
        test('emits a stored $mode', () async {
          await loadStored(mode);

          expect(cubit.state, mode);
          expect(emitted, [mode]);
        });

        test('does not write a restored $mode back to storage', () async {
          await loadStored(mode);

          expect(storage.writes, isEmpty);
        });

        test('settles on a restored $mode, so selecting it again does '
            'nothing', () async {
          await loadStored(mode);

          cubit.setTheme(mode);
          await pumpEventQueue();

          expect(emitted, [mode]);
          expect(storage.writes, isEmpty);
        });
      }

      test('settles on a restored ThemeMode.dark, so selecting it again '
          'does nothing', () async {
        await loadStored(ThemeMode.dark);

        cubit.setTheme(ThemeMode.dark);
        await pumpEventQueue();

        expect(cubit.state, ThemeMode.dark);
        expect(emitted, isEmpty);
        expect(storage.writes, isEmpty);
      });

      test('ignores the stored mode when setTheme was called before the '
          'read resolved', () async {
        final loading = cubit.load();
        cubit.setTheme(ThemeMode.light);
        storage.completeRead(ThemeMode.system);
        await loading;
        await pumpEventQueue();

        expect(cubit.state, ThemeMode.light);
        expect(emitted, [ThemeMode.light]);
        expect(storage.writes, [ThemeMode.light]);
      });

      test(
        'ignores the stored mode when setTheme was called before load',
        () async {
          cubit.setTheme(ThemeMode.light);
          await loadStored(ThemeMode.system);

          expect(cubit.state, ThemeMode.light);
          expect(emitted, [ThemeMode.light]);
          expect(storage.writes, [ThemeMode.light]);
        },
      );

      test(
        'reads again but applies nothing when called a second time',
        () async {
          await loadStored(ThemeMode.light);
          await loadStored(ThemeMode.system);

          expect(storage.readCount, 2);
          expect(cubit.state, ThemeMode.light);
          expect(emitted, [ThemeMode.light]);
          expect(storage.writes, isEmpty);
        },
      );

      test('applies nothing when the cubit is closed while the read is in '
          'flight', () async {
        final loading = cubit.load();
        await cubit.close();
        storage.completeRead(ThemeMode.light);
        await loading;
        await pumpEventQueue();

        expect(cubit.state, ThemeMode.dark);
        expect(emitted, isEmpty);
        expect(observer.errors, isEmpty);
      });

      group('when the read fails', () {
        late ThemeStorageException error;

        setUp(() => error = ThemeStorageException('read failed'));

        test('reports the error and leaves the state untouched', () async {
          final loading = cubit.load();
          storage.failRead(error);
          await loading;
          await pumpEventQueue();

          expect(observer.errors, [same(error)]);
          expect(cubit.state, ThemeMode.dark);
          expect(emitted, isEmpty);
          expect(storage.writes, isEmpty);
        });

        test('completes normally instead of throwing', () async {
          final loading = cubit.load();
          storage.failRead(error);

          await expectLater(loading, completes);
        });

        test('leaves the cubit unsettled, so the first selection is still '
            'persisted', () async {
          final loading = cubit.load();
          storage.failRead(error);
          await loading;

          cubit.setTheme(ThemeMode.dark);
          await pumpEventQueue();

          expect(emitted, isEmpty);
          expect(storage.writes, [ThemeMode.dark]);
        });

        test(
          'reports nothing when the cubit was closed in the meantime',
          () async {
            final loading = cubit.load();
            await cubit.close();
            storage.failRead(error);
            await loading;
            await pumpEventQueue();

            expect(observer.errors, isEmpty);
          },
        );
      });
    });

    group('setTheme', () {
      test('persists the current mode without emitting while the cubit is '
          'unsettled', () async {
        cubit.setTheme(ThemeMode.dark);
        await pumpEventQueue();

        expect(cubit.state, ThemeMode.dark);
        expect(emitted, isEmpty);
        expect(storage.writes, [ThemeMode.dark]);
      });

      test('does nothing when the mode is the settled state', () async {
        cubit.setTheme(ThemeMode.dark);
        cubit.setTheme(ThemeMode.dark);
        await pumpEventQueue();

        expect(cubit.state, ThemeMode.dark);
        expect(emitted, isEmpty);
        expect(storage.writes, [ThemeMode.dark]);
      });

      for (final mode in [ThemeMode.light, ThemeMode.system]) {
        test('emits and persists a change to $mode', () async {
          cubit.setTheme(mode);
          await pumpEventQueue();

          expect(cubit.state, mode);
          expect(emitted, [mode]);
          expect(storage.writes, [mode]);
        });
      }

      test('updates the state synchronously', () {
        cubit.setTheme(ThemeMode.light);

        expect(cubit.state, ThemeMode.light);
      });

      test('ignores a repeat of the mode it just changed to', () async {
        cubit.setTheme(ThemeMode.light);
        cubit.setTheme(ThemeMode.light);
        await pumpEventQueue();

        expect(emitted, [ThemeMode.light]);
        expect(storage.writes, [ThemeMode.light]);
      });

      test('emits and persists successive changes in order', () async {
        cubit.setTheme(ThemeMode.light);
        cubit.setTheme(ThemeMode.system);
        cubit.setTheme(ThemeMode.dark);
        await pumpEventQueue();

        const expected = [ThemeMode.light, ThemeMode.system, ThemeMode.dark];
        expect(cubit.state, ThemeMode.dark);
        expect(emitted, expected);
        expect(storage.writes, expected);
      });

      test('never reads from storage', () async {
        cubit.setTheme(ThemeMode.light);
        await pumpEventQueue();

        expect(storage.readCount, 0);
      });

      group('when the write fails', () {
        late ThemeStorageException error;

        setUp(() {
          error = ThemeStorageException('write failed');
          storage.writeError = error;
        });

        test('reports the error and still emits the change', () async {
          cubit.setTheme(ThemeMode.light);
          await pumpEventQueue();

          expect(observer.errors, [same(error)]);
          expect(cubit.state, ThemeMode.light);
          expect(emitted, [ThemeMode.light]);
          expect(storage.writes, isEmpty);
        });

        test(
          'reports nothing when the cubit was closed in the meantime',
          () async {
            cubit.setTheme(ThemeMode.light);
            await cubit.close();
            await pumpEventQueue();

            expect(observer.errors, isEmpty);
            expect(cubit.state, ThemeMode.light);
          },
        );
      });
    });
  });
}
