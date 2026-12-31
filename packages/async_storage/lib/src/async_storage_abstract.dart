// packages/async_storage/lib/src/async_storage_abstract.dart
/// Contract for asynchronous, on-device key-value storage of atomic
/// values.
///
/// Consumers depend on this abstraction rather than on a concrete
/// storage mechanism, so implementations can be swapped or faked in
/// tests.
abstract class AsyncStorageAbstract {
  /// Clears a preference value
  Future<void> clear(String key);

  /// Returns the string stored under [key].
  ///
  /// Completes with `null` when no value is stored under [key].
  Future<String?> getString(String key);

  /// Stores [value] under [key], replacing any existing value.
  ///
  /// Completes once the write has finished.
  Future<void> setString(String key, {required String value});
}
