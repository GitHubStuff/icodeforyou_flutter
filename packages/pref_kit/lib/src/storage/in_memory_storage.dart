// packages/pref_kit/lib/src/storage/in_memory_storage.dart

import 'package:custom_errors/custom_errors.dart'
    show AlreadyInitializedError, NotInitializedError;
import 'package:pref_kit/src/domain/storage_abstract.dart' show StorageAbstract;

/// An in-memory implementation of [StorageAbstract] backed by a [Map].
///
/// Values live only as long as this object does: nothing is written to
/// disk, and each [InMemoryStorage] object holds its own entries.
class InMemoryStorage implements StorageAbstract {
  /// The name reported by the errors this class throws.
  static const String _name = 'InMemoryStorage';

  /// The stored entries, or `null` until [initialize] has been called.
  Map<String, String>? _entries;

  /// The stored entries of an initialized storage.
  ///
  /// Throws [NotInitializedError] if [initialize] was not called beforehand.
  Map<String, String> get _initializedEntries {
    final entries = _entries;
    if (entries == null) throw NotInitializedError(_name);
    return entries;
  }

  /// Creates the empty in-memory store for this object.
  ///
  /// Throws [AlreadyInitializedError] if called more than once on the same
  /// object.
  /// Returns `true` upon successful initialization.
  @override
  Future<bool> initialize() async {
    if (_entries != null) throw AlreadyInitializedError(_name);
    _entries = <String, String>{};
    return true;
  }

  /// Retrieves the string associated with [stringKey].
  ///
  /// Returns [defaultValue] if no value is associated with [stringKey].
  /// Throws [NotInitializedError] if [initialize] was not called beforehand.
  @override
  Future<String?> getString(String stringKey, {String? defaultValue}) async {
    return _initializedEntries[stringKey] ?? defaultValue;
  }

  /// Stores a [string] under the provided [stringKey].
  ///
  /// Returns `true` once the value is stored.
  /// Throws [NotInitializedError] if [initialize] was not called beforehand.
  @override
  Future<bool> setString(String stringKey, {required String string}) async {
    _initializedEntries[stringKey] = string;
    return true;
  }
}
