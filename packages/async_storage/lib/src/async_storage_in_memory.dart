// packages/async_storage/lib/src/async_storage_in_memory.dart
import 'async_storage_abstract.dart' show AsyncStorageAbstract;

/// [AsyncStorageAbstract] implementation backed by a [Map].
///
/// Values live only as long as the instance does, and every instance
/// has its own storage. Nothing is written to the device and no
/// platform plugin is needed, which makes it suitable for tests.
class AsyncStorageInMemory implements AsyncStorageAbstract {
  final _storage = <String, String>{};

  @override
  Future<void> clear(String key) async => _storage.remove(key);

  @override
  Future<String?> getString(String key) async => _storage[key];

  @override
  Future<void> setString(String key, {required String value}) async =>
      _storage[key] = value;
}
