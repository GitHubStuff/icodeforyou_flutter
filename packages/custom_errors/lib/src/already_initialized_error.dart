// packages/custom_errors/lib/src/already_initialized_error.dart

/// Error thrown on an attempt to initialize something that is already
/// initialized.
///
/// Indicates that a one-time setup step was run a second time, which would
/// replace or duplicate state that is already in use.
class AlreadyInitializedError extends Error {
  /// Creates an [AlreadyInitializedError] with the specified [message].
  ///
  /// The [message] typically identifies the variable, property, or
  /// component that was already initialized.
  AlreadyInitializedError(this.message);

  /// A description or name of the already-initialized entity.
  final String message;

  @override
  String toString() =>
      'AlreadyInitializedError: $message has been initialized already';
}
