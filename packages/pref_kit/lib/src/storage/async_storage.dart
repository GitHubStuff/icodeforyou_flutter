// packages/pref_kit/lib/src/storage/async_storage.dart

import 'package:custom_errors/custom_errors.dart'
    show AlreadyInitializedError, NotInitializedError;
import 'package:pref_kit/src/domain/storage_abstract.dart' show StorageAbstract;
import 'package:shared_preferences/shared_preferences.dart'
    show SharedPreferencesAsync;

/// An asynchronous implementation of [StorageAbstract] backed by
/// [SharedPreferencesAsync].
class AsyncStorage implements StorageAbstract {
  /// The shared underlying [SharedPreferencesAsync] instance across all calls.
  static SharedPreferencesAsync? _asyncPrefs;

  /// Initializes the underlying [SharedPreferencesAsync] service instance.
  ///
  /// Throws [AlreadyInitializedError] if called more than once.
  /// Returns `true` upon successful initialization.
  @override
  Future<bool> initialize() async {
    if (_asyncPrefs != null) throw AlreadyInitializedError('AsyncStorage');
    _asyncPrefs = SharedPreferencesAsync();
    return _asyncPrefs != null;
  }

  /// Retrieves a persisted string associated with [stringKey].
  ///
  /// Returns [defaultValue] if no value is associated with [stringKey].
  /// Throws [NotInitializedError] if [initialize] was not called beforehand.
  @override
  Future<String?> getString(String stringKey, {String? defaultValue}) async {
    if (_asyncPrefs == null) throw NotInitializedError('AsynPrefs');
    final string = await _asyncPrefs!.getString(stringKey);
    return string ?? defaultValue;
  }

  /// Stores a [string] under the provided [stringKey].
  ///
  /// Returns `true` once the write operation is complete.
  /// Throws [NotInitializedError] if [initialize] was not called beforehand.
  @override
  Future<bool> setString(String stringKey, {required String string}) async {
    if (_asyncPrefs == null) throw NotInitializedError('AsynPrefs');
    await _asyncPrefs!.setString(stringKey, string);
    return true;
  }
}
