// packages/pref_kit/lib/src/domain/storage_abstract.dart

/// Contract defining key-value persistent storage operations.
///
/// Implementations act as adapters for underlying storage mechanisms such as
/// shared preferences, secure storage, or in-memory caches.
abstract class StorageAbstract {
  /// Prepares the storage medium for read and write operations.
  ///
  /// Returns `true` if initialization completes successfully; otherwise,
  /// returns `false`.
  Future<bool> initialize();

  /// Reads a string value associated with [stringKey].
  ///
  /// Returns [defaultValue] if [stringKey] is not found or if the operation
  /// fails.
  Future<String?> getString(String stringKey, {String? defaultValue});

  /// Persists a [string] value under the specified [stringKey].
  ///
  /// Returns `true` if the write operation succeeds, or `false` on failure.
  Future<bool> setString(String stringKey, {required String string});
}
