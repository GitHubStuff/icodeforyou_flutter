// packages/haptic_widget/test/src/primary_haptic_cubit_test.dart

import 'dart:async' show Completer;

import 'package:async_storage/async_storage.dart' show AsyncStorageAbstract;
import 'package:flutter_test/flutter_test.dart';
import 'package:haptic_intensity/haptic_intensity.dart' show HapticIntensity;
import 'package:haptic_widget/src/haptic_cubit.dart' show HapticCubit;

const _key = 'PrimaryHaptic.cubit.storage.key';

final Iterable<HapticIntensity> _concrete = HapticIntensity.values.where(
  (intensity) => intensity != HapticIntensity.primary,
);

/// Keeps values in memory, and holds every call until [gate] completes.
final class _AsyncStorageMock implements AsyncStorageAbstract {
  final Map<String, String?> values = {};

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
  late HapticCubit cubit;

  void expectIntensity(HapticIntensity intensity) {
    expect(cubit.state, intensity);
    expect(HapticIntensity.primaryTarget, intensity);
  }

  setUp(() {
    HapticIntensity.resetPrimaryTarget();
    storage = _AsyncStorageMock();
    cubit = HapticCubit(storage: storage);
  });

  tearDown(() async {
    await cubit.close();
    HapticIntensity.resetPrimaryTarget();
  });

  group('PrimaryHapticCubit', () {
    test('starts with the current primaryTarget', () async {
      HapticIntensity.primaryTarget = HapticIntensity.heavyImpact;
      final other = HapticCubit(storage: storage);
      addTearDown(other.close);

      expect(other.state, HapticIntensity.heavyImpact);
    });

    group('load', () {
      for (final intensity in _concrete) {
        test('applies and emits the stored ${intensity.name}', () async {
          storage.values[_key] = intensity.name;

          await cubit.load();

          expectIntensity(intensity);
        });
      }

      for (final stored in [null, 'earthquake', HapticIntensity.primary.name]) {
        test('changes nothing when $stored is stored', () async {
          if (stored != null) storage.values[_key] = stored;

          await cubit.load();

          expectIntensity(.lightImpact);
        });
      }

      test('changes nothing when closed during the read', () async {
        final gate = storage.gate = Completer<void>();
        storage.values[_key] = HapticIntensity.heavyImpact.name;

        final load = cubit.load();
        await cubit.close();
        gate.complete();
        await load;

        expectIntensity(.lightImpact);
      });

      test('does not undo a choice made during the read', () async {
        final gate = storage.gate = Completer<void>();
        storage.values[_key] = HapticIntensity.heavyImpact.name;

        final load = cubit.load();
        final set = cubit.setPrimaryHaptic(HapticIntensity.none);
        gate.complete();
        await Future.wait([load, set]);

        expectIntensity(HapticIntensity.none);
      });
    });

    group('setPrimaryHaptic', () {
      for (final intensity in _concrete) {
        test('persists, applies and emits ${intensity.name}', () async {
          await cubit.setPrimaryHaptic(intensity);

          expect(storage.values, {_key: intensity.name});
          expectIntensity(intensity);
        });
      }

      test('rejects primary and persists nothing', () async {
        await expectLater(
          cubit.setPrimaryHaptic(HapticIntensity.primary),
          throwsArgumentError,
        );

        expect(storage.values, isEmpty);
        expectIntensity(.lightImpact);
      });

      test('takes effect before the write completes', () async {
        final gate = storage.gate = Completer<void>();

        final set = cubit.setPrimaryHaptic(HapticIntensity.none);

        expect(storage.values, isEmpty);
        expectIntensity(HapticIntensity.none);

        gate.complete();
        await set;
        expect(storage.values, {_key: HapticIntensity.none.name});
      });

      test('takes effect even when the write fails', () async {
        final gate = storage.gate = Completer<void>();

        final set = cubit.setPrimaryHaptic(HapticIntensity.none);
        gate.completeError(StateError('disk full'));

        await expectLater(set, throwsStateError);
        expectIntensity(HapticIntensity.none);
      });

      test('does nothing once closed', () async {
        await cubit.close();

        await cubit.setPrimaryHaptic(HapticIntensity.heavyImpact);

        expect(storage.values, isEmpty);
        expectIntensity(.lightImpact);
      });
    });

    test('a new cubit loads the choice a previous one persisted', () async {
      await cubit.setPrimaryHaptic(HapticIntensity.none);
      HapticIntensity.resetPrimaryTarget();
      final next = HapticCubit(storage: storage);
      addTearDown(next.close);

      await next.load();

      expect(next.state, HapticIntensity.none);
      expect(HapticIntensity.primaryTarget, HapticIntensity.none);
    });
  });
}
