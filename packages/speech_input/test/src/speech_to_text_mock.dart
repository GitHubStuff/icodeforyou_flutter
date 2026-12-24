// packages/speech_input/test/src/speech_to_text_mock.dart
import 'package:flutter_test/flutter_test.dart' show Fake;
import 'package:speech_to_text/speech_recognition_error.dart' show SpeechRecognitionError;
import 'package:speech_to_text/speech_recognition_result.dart' show SpeechRecognitionResult;
import 'package:speech_to_text/speech_to_text.dart';

/// Records the calls it receives and plays back platform events.
final class SpeechToTextMock extends Fake implements SpeechToText {
  /// Names of the methods called, in order.
  final List<String> calls = [];

  /// What [initialize] returns.
  bool isInitialized = true;

  /// What [initialize] throws, if anything.
  Exception? initializeException;

  /// What [listen] throws, if anything.
  Exception? listenException;

  /// Runs while [listen] is in progress.
  Future<void> Function()? duringListen;

  /// The options of the last [listen].
  SpeechListenOptions? listenOptions;

  SpeechResultListener? _onResult;

  @override
  SpeechStatusListener? statusListener;

  @override
  SpeechErrorListener? errorListener;

  /// Plays back recognized [words].
  void hear(String words) => _onResult!(
    SpeechRecognitionResult.fromJson({
      'alternates': [
        {'recognizedWords': words, 'confidence': 1.0},
      ],
      'resultType': 0,
      'finalResult': false,
    }),
  );

  /// Plays back a [status].
  void report(String status) => statusListener!(status);

  /// Plays back an error.
  void fail(String code, {required bool isPermanent}) =>
      errorListener!(SpeechRecognitionError(code, isPermanent));

  @override
  Future<bool> initialize({
    SpeechErrorListener? onError,
    SpeechStatusListener? onStatus,
    dynamic debugLogging = false,
    Duration finalTimeout = SpeechToText.defaultFinalTimeout,
    List<SpeechConfigOption>? options,
  }) async {
    calls.add('initialize');
    if (initializeException case final exception?) throw exception;
    return isInitialized;
  }

  @override
  Future<dynamic> listen({
    SpeechResultListener? onResult,
    Duration? listenFor,
    Duration? pauseFor,
    String? localeId,
    SpeechSoundLevelChange? onSoundLevelChange,
    dynamic cancelOnError = false,
    dynamic partialResults = true,
    dynamic onDevice = false,
    ListenMode listenMode = ListenMode.confirmation,
    dynamic sampleRate = 0,
    SpeechListenOptions? listenOptions,
  }) async {
    calls.add('listen');
    if (listenException case final exception?) throw exception;
    _onResult = onResult;
    this.listenOptions = listenOptions;
    await duringListen?.call();
  }

  @override
  Future<void> stop() async => calls.add('stop');

  @override
  Future<void> cancel() async => calls.add('cancel');
}
