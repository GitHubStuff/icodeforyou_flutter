// packages/pref_kit/test/src/storage/in_memory_storage_test.dart

import 'package:custom_errors/custom_errors.dart'
    show AlreadyInitializedError, NotInitializedError;
import 'package:flutter_test/flutter_test.dart';
import 'package:pref_kit/src/storage/in_memory_storage.dart';

void main() {
  group('InMemoryStorage', () {
    late InMemoryStorage storage;

    setUp(() {
      storage = InMemoryStorage();
    });

    group('initialize', () {
      test('returns true on the first call', () async {
        expect(await storage.initialize(), isTrue);
      });

      test('throws AlreadyInitializedError on a second call', () async {
        await storage.initialize();

        await expectLater(
          storage.initialize(),
          throwsA(isA<AlreadyInitializedError>()),
        );
      });
    });

    group('getString', () {
      test('throws NotInitializedError before initialize', () async {
        await expectLater(
          storage.getString('key'),
          throwsA(isA<NotInitializedError>()),
        );
      });

      test('returns null for a missing key without a default', () async {
        await storage.initialize();

        expect(await storage.getString('missing'), isNull);
      });

      test('returns defaultValue for a missing key', () async {
        await storage.initialize();

        expect(
          await storage.getString('missing', defaultValue: 'fallback'),
          'fallback',
        );
      });

      test('returns the stored value', () async {
        await storage.initialize();
        await storage.setString('key', string: 'value');

        expect(await storage.getString('key'), 'value');
      });

      test('prefers the stored value over defaultValue', () async {
        await storage.initialize();
        await storage.setString('key', string: 'value');

        expect(
          await storage.getString('key', defaultValue: 'fallback'),
          'value',
        );
      });
    });

    group('setString', () {
      test('throws NotInitializedError before initialize', () async {
        await expectLater(
          storage.setString('key', string: 'value'),
          throwsA(isA<NotInitializedError>()),
        );
      });

      test('returns true once the value is stored', () async {
        await storage.initialize();

        expect(await storage.setString('key', string: 'value'), isTrue);
      });

      test('overwrites the value already stored under a key', () async {
        await storage.initialize();
        await storage.setString('key', string: 'first');
        await storage.setString('key', string: 'second');

        expect(await storage.getString('key'), 'second');
      });
    });

    test('each object holds its own entries', () async {
      final other = InMemoryStorage();
      await storage.initialize();
      await other.initialize();

      await storage.setString('key', string: 'value');

      expect(await other.getString('key'), isNull);
    });
  });
}
