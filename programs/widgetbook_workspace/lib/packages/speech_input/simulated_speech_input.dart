// programs/widgetbook_workspace/lib/packages/speech_input/simulated_speech_input.dart

import 'package:flutter/foundation.dart' show ValueChanged;
import 'package:speech_input/speech_input.dart'
    show SpeechInputAbstract, SpeechInputError;

/// Hears [words] at once, without a microphone or a permission.
final class SimulatedSpeechInput implements SpeechInputAbstract {
  /// Creates speech input that always hears [words].
  new({required this.words});

  /// What every session hears.
  final String words;

  ValueChanged<bool>? _onListening;

  @override
  Future<void> start({
    required ValueChanged<bool> onListening,
    required ValueChanged<String> onWords,
    required ValueChanged<SpeechInputError> onError,
  }) async {
    _onListening = onListening;
    onListening(true);
    onWords(words);
  }

  @override
  Future<void> stop() async {
    _onListening?.call(false);
    _onListening = null;
  }

  @override
  Future<void> cancel() async => _onListening = null;
}
