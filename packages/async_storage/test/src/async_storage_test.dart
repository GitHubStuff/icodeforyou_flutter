// packages/async_storage/test/src/async_storage_test.dart
import 'package:async_storage/async_storage.dart'
    show AsyncStorage, AsyncStorageAbstract;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  group('AsyncStorage', () {
    late AsyncStorageAbstract storage;

    setUp(() {
      // SharedPreferencesAsync throws unless a platform is registered.
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      storage = AsyncStorage();
    });

    tearDown(() {
      SharedPreferencesAsyncPlatform.instance = null;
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

    test('shares the platform store between instances', () async {
      await storage.setString('key', value: 'value');

      expect(await AsyncStorage().getString('key'), 'value');
    });
  });
}
