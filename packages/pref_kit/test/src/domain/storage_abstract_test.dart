// packages/pref_kit/test/src/domain/storage_abstract_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:pref_kit/pref_kit.dart' show StorageAbstract;

/// Reusable contract test suite ensuring any [StorageAbstract] implementation
/// adheres to the behavioral contract defined by the domain layer (LSP).
void testStorageContract(
  String implementationName, {
  required Future<StorageAbstract> Function() createStorage,
  Future<void> Function()? tearDownStorage,
}) {
  group('StorageAbstract Contract ($implementationName)', () {
    late StorageAbstract storage;

    setUp(() async {
      storage = await createStorage();
      await storage.initialize();
    });

    tearDown(() async {
      if (tearDownStorage != null) {
        await tearDownStorage();
      }
    });

    test('initialize returns true on first call', () async {
      final uninitialized = await createStorage();
      final result = await uninitialized.initialize();
      expect(result, isTrue);
    });

    test(
      'getString returns null when key does not exist and no default',
      () async {
        final result = await storage.getString('non_existent_key');
        expect(result, isNull);
      },
    );

    test('getString returns defaultValue when key does not exist', () async {
      final result = await storage.getString(
        'missing_key',
        defaultValue: 'fallback_value',
      );
      expect(result, equals('fallback_value'));
    });

    test('setString persists value and getString retrieves it', () async {
      const key = 'session_token';
      const expected = 'abc_123';

      final success = await storage.setString(key, string: expected);
      expect(success, isTrue);

      final retrieved = await storage.getString(key);
      expect(retrieved, equals(expected));
    });

    test('setString overwrites previously stored value', () async {
      const key = 'user_name';

      await storage.setString(key, string: 'initial_name');
      await storage.setString(key, string: 'updated_name');

      final result = await storage.getString(key);
      expect(result, equals('updated_name'));
    });
  });
}

void main() {
  // Test against a minimal fake/in-memory adapter inside the domain test file
  // to ensure the contract harness itself is self-validating.
  testStorageContract(
    'FakeStorage',
    createStorage: () async => _FakeStorage(),
  );
}

class _FakeStorage implements StorageAbstract {
  final Map<String, String> _data = <String, String>{};
  bool _initialized = false;

  @override
  Future<bool> initialize() async {
    _initialized = true;
    return _initialized;
  }

  @override
  Future<String?> getString(String stringKey, {String? defaultValue}) async {
    return _data[stringKey] ?? defaultValue;
  }

  @override
  Future<bool> setString(String stringKey, {required String string}) async {
    _data[stringKey] = string;
    return true;
  }
}
