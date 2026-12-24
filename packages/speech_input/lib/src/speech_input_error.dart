// packages/speech_input/lib/src/speech_input_error.dart
import 'package:flutter/foundation.dart' show immutable;

/// The reason a dictation session ended abnormally.
@immutable
final class SpeechInputError {
  /// Creates an error for a session that failed. Another may be started.
  const SpeechInputError({required this.code}) : isUnavailable = false;

  // coverage:ignore-start
  /// Creates an error for a device that cannot dictate: permission was
  /// denied, or it has no speech recognizer.
  const SpeechInputError.unavailable()
    : code = 'speech_unavailable',
      isUnavailable = true;
  // coverage:ignore-end

  /// The platform's identifier for the failure, for logging.
  final String code;

  /// Whether starting another session is pointless.
  final bool isUnavailable;

  @override
  String toString() => 'SpeechInputError($code)';
}
