// packages/async_storage/test/src/async_storage_in_memory_test.dart
import 'package:async_storage/async_storage.dart'
    show AsyncStorageAbstract, AsyncStorageInMemory;
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AsyncStorageInMemory', () {
    late AsyncStorageAbstract storage;

    setUp(() {
      storage = AsyncStorageInMemory();
    });

    test('returns null when no value is stored under the key', () async {
      expect(await storage.getString('missing'), isNull);
    });

    test('returns the stored value', () async {
      await storage.setString('key', value: 'value');

      expect(await storage.getString('key'), 'value');
    });

    test('replaces an existing value', () async {
      await storage.setString('key', value: 'old');
      await storage.setString('key', value: 'new');

      expect(await storage.getString('key'), 'new');
    });

    test('keeps values under different keys apart', () async {
      await storage.setString('a', value: '1');
      await storage.setString('b', value: '2');

      expect(await storage.getString('a'), '1');
      expect(await storage.getString('b'), '2');
    });

    test('does not share values between instances', () async {
      await storage.setString('key', value: 'value');

      expect(await AsyncStorageInMemory().getString('key'), isNull);
    });
  });
}
