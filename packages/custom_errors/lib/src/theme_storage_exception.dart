// packages/custom_errors/lib/src/theme_storage_exception.dart

/// Exception thrown when persisted theme state cannot be read or written.
///
/// Unlike the `Error` types in this package, this reports a recoverable
/// runtime failure, not a programmer fault. Callers are expected to catch
/// it and fall back, retry, or report the failure to the user.
class ThemeStorageException implements Exception {
  /// Creates a [ThemeStorageException] with the specified [message].
  ///
  /// The [message] typically names the storage operation that failed,
  /// such as `ThemeMode write`.
  ThemeStorageException(this.message);

  /// A description or name of the storage operation that failed.
  final String message;

  @override
  String toString() => 'ThemeStorageException: $message failed';
}
