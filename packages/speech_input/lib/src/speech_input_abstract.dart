// packages/speech_input/lib/src/speech_input_abstract.dart
import 'package:flutter/foundation.dart' show ValueChanged;
import 'package:speech_input/src/speech_input_error.dart' show SpeechInputError;

/// Turns speech into text, one session at a time.
abstract interface class SpeechInputAbstract {
  /// Starts a session, ending any session already in progress.
  ///
  /// Asks for microphone and speech permission the first time it is called.
  ///
  /// * [onListening] receives `true` when the microphone opens and `false`
  ///   when it closes, including when the platform closes it on its own.
  /// * [onWords] receives everything heard so far in this session, not just
  ///   the latest words. It may still be called shortly after the microphone
  ///   closes, because the recognizer refines its last result.
  /// * [onError] ends the session. No callback follows it.
  Future<void> start({
    required ValueChanged<bool> onListening,
    required ValueChanged<String> onWords,
    required ValueChanged<SpeechInputError> onError,
  });

  /// Closes the microphone and lets the last words arrive.
  Future<void> stop();

  /// Closes the microphone and discards the session. No callback follows.
  Future<void> cancel();
}
