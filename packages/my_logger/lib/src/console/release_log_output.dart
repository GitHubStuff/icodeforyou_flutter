// packages/my_logger/lib/src/console/release_log_output.dart

part of 'my_logger.dart';

/// Prints log lines to the console in release builds.
///
/// Every line is prefixed with the message's tag. When the message carries
/// an error, the error follows on a line of its own:
///
/// ```text
/// [tag] 12:00:00.000 Something failed
/// Error: Exception: the cause
/// ```
final class _ReleaseLogOutput implements _LogOutput {
  const _ReleaseLogOutput();

  @override
  String write(String formattedMessage, _LogMessage message) {
    final line = '[${message.normalizedTag}] $formattedMessage';
    final error = message.error;
    final output = error == null ? line : '$line\nError: $error';

    // ignore: avoid_print  document_ignores
    print(output);
    return output;
  }
}
