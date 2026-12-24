// packages/custom_errors/lib/src/plugin_error.dart

/// Thrown when a plugin encounters an unrecoverable failure during operation.
class PluginError extends Error {
  /// Creates a [PluginError] with an explanatory [message].
  ///
  /// The [message] typically names the plugin or the call that failed, and
  /// may carry the underlying exception.
  PluginError(this.message);

  /// A description or name of the plugin call that failed.
  final String message;

  @override
  String toString() => 'PluginError: $message faulted on call';
}
