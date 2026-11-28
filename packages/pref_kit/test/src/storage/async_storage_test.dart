// packages/pref_kit/test/src/storage/async_storage_test.dart

import 'package:custom_errors/custom_errors.dart'
    show AlreadyInitializedError, NotInitializedError;
import 'package:flutter_test/flutter_test.dart';
import 'package:pref_kit/src/domain/storage_abstract.dart';
import 'package:pref_kit/src/storage/async_storage.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  group('AsyncStorage', () {
    test('implements StorageAbstract contract', () {
      final storage = AsyncStorage();
      expect(storage, isA<StorageAbstract>());
    });

    group('when uninitialized', () {
      test('getString throws NotInitializedError', () async {
        final storage = AsyncStorage();

        expect(
          () => storage.getString('test_key'),
          throwsA(isA<NotInitializedError>()),
        );
      });

      test('setString throws NotInitializedError', () async {
        final storage = AsyncStorage();

        expect(
          () => storage.setString('test_key', string: 'value'),
          throwsA(isA<NotInitializedError>()),
        );
      });
    });

    group('when initialized', () {
      test('initialize sets up underlying instance and returns true', () async {
        final storage = AsyncStorage();

        final result = await storage.initialize();

        expect(result, isTrue);
      });

      test('initialize throws AlreadyInitializedError on re-init', () async {
        final storage = AsyncStorage();

        expect(
          () => storage.initialize(),
          throwsA(isA<AlreadyInitializedError>()),
        );
      });

      test('setString persists string value and returns true', () async {
        final storage = AsyncStorage();

        final result = await storage.setString(
          'auth_token',
          string: 'xyz_123',
        );

        expect(result, isTrue);
      });

      test('getString returns persisted value for existing key', () async {
        final storage = AsyncStorage();

        final value = await storage.getString('auth_token');

        expect(value, equals('xyz_123'));
      });

      test(
        'getString returns null when key does not exist and no default provided',
        () async {
          final storage = AsyncStorage();

          final value = await storage.getString('non_existent_key');

          expect(value, isNull);
        },
      );

      test(
        'getString returns defaultValue when key does not exist',
        () async {
          final storage = AsyncStorage();

          final value = await storage.getString(
            'missing_key',
            defaultValue: 'default_fallback',
          );

          expect(value, equals('default_fallback'));
        },
      );
    });
  });
}
