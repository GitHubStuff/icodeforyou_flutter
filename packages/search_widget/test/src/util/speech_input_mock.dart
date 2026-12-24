// packages/search_widget/test/src/util/speech_input_mock.dart
import 'package:flutter/foundation.dart' show ValueChanged;
import 'package:speech_input/speech_input.dart';

/// Records the calls it receives and exposes the session's callbacks.
final class SpeechInputMock implements SpeechInputAbstract {
  /// Names of the methods called, in order.
  final List<String> calls = [];

  /// The callbacks of the last [start].
  late ValueChanged<bool> onListening;

  /// See [onListening].
  late ValueChanged<String> onWords;

  /// See [onListening].
  late ValueChanged<SpeechInputError> onError;

  @override
  Future<void> start({
    required ValueChanged<bool> onListening,
    required ValueChanged<String> onWords,
    required ValueChanged<SpeechInputError> onError,
  }) async {
    calls.add('start');
    this.onListening = onListening;
    this.onWords = onWords;
    this.onError = onError;
  }

  @override
  Future<void> stop() async => calls.add('stop');

  @override
  Future<void> cancel() async => calls.add('cancel');
}
