// packages/async_storage/lib/src/async_storage.dart
import 'package:shared_preferences/shared_preferences.dart'
    show SharedPreferencesAsync;

import 'async_storage_abstract.dart' show AsyncStorageAbstract;

/// [AsyncStorageAbstract] implementation backed by
/// [SharedPreferencesAsync].
///
/// Reads and writes go straight to the platform's preferences store;
/// nothing is cached in memory.
class AsyncStorage implements AsyncStorageAbstract {
  final _storage = SharedPreferencesAsync();

  @override
  Future<void> clear(String key) => _storage.clear(allowList: {key});

  @override
  Future<String?> getString(String key) => _storage.getString(key);

  @override
  Future<void> setString(String key, {required String value}) =>
      _storage.setString(key, value);
}
