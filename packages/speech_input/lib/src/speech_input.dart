// packages/speech_input/lib/src/speech_input.dart
import 'package:flutter/foundation.dart' show ValueChanged;
import 'package:speech_input/src/speech_input_abstract.dart'
    show SpeechInputAbstract;
import 'package:speech_input/src/speech_input_error.dart' show SpeechInputError;
import 'package:speech_to_text/speech_recognition_error.dart'
    show SpeechRecognitionError;
import 'package:speech_to_text/speech_to_text.dart'
    show ListenFailedException, ListenMode, SpeechListenOptions, SpeechToText;

/// A [SpeechInputAbstract] backed by the `speech_to_text` plugin.
final class SpeechInput implements SpeechInputAbstract {
  /// Creates a speech input. [speechToText] is replaceable for testing.
  SpeechInput({SpeechToText? speechToText})
    : _speechToText = speechToText ?? SpeechToText();

  final SpeechToText _speechToText;

  _Session? _session;

  @override
  Future<void> start({
    required ValueChanged<bool> onListening,
    required ValueChanged<String> onWords,
    required ValueChanged<SpeechInputError> onError,
  }) async {
    final superseded = _session;
    final session = _Session(
      onListening: onListening,
      onWords: onWords,
      onError: onError,
    );
    _session = session;
    superseded?.onListening(false);

    if (!await _prepare()) {
      _fail(session, const SpeechInputError.unavailable());
      return;
    }
    // The plugin requires every session to be ended explicitly, even one
    // that timed out, before the next one starts.
    if (_isCurrent(session)) await _speechToText.cancel();
    if (_isCurrent(session)) await _listen(session);
  }

  @override
  Future<void> stop() async {
    if (_session == null) return;
    await _speechToText.stop();
  }

  @override
  Future<void> cancel() async {
    if (_session == null) return;
    _session = null;
    await _speechToText.cancel();
  }

  /// Initializes the plugin and returns whether the device can dictate.
  ///
  /// The listeners are assigned rather than passed to `initialize`, which
  /// ignores its arguments once the shared plugin instance is initialized.
  Future<bool> _prepare() async {
    try {
      final isAvailable = await _speechToText.initialize();
      _speechToText
        ..statusListener = _onStatus
        ..errorListener = _onError;
      return isAvailable;
    } on Exception {
      return false;
    }
  }

  Future<void> _listen(_Session session) async {
    try {
      await _speechToText.listen(
        onResult: (result) {
          if (_isCurrent(session)) session.onWords(result.recognizedWords);
        },
        listenOptions: SpeechListenOptions(
          cancelOnError: true,
          listenMode: ListenMode.search,
        ),
      );
    } on ListenFailedException catch (error) {
      _fail(
        session,
        SpeechInputError(code: error.message ?? 'error_listen_failed'),
      );
    }
    // A cancel during the call above can reach the platform before the
    // microphone opens, which would leave it open with nobody listening.
    if (_session == null) await _speechToText.cancel();
  }

  void _onStatus(String status) {
    final session = _session;
    if (session == null) return;

    final isListening = status == SpeechToText.listeningStatus;
    // Until this session's microphone opens, a closing status belongs to
    // the session before it.
    if (isListening == session.isMicrophoneOpen) return;
    session.isMicrophoneOpen = isListening;
    session.onListening(isListening);
  }

  void _onError(SpeechRecognitionError error) {
    final session = _session;
    if (session == null || !error.permanent) return;
    _fail(session, SpeechInputError(code: error.errorMsg));
  }

  void _fail(_Session session, SpeechInputError error) {
    if (!_isCurrent(session)) return;
    _session = null;
    session.onError(error);
  }

  bool _isCurrent(_Session session) => identical(session, _session);
}

/// The callbacks and microphone state of one session.
final class _Session {
  _Session({
    required this.onListening,
    required this.onWords,
    required this.onError,
  });

  final ValueChanged<bool> onListening;
  final ValueChanged<String> onWords;
  final ValueChanged<SpeechInputError> onError;

  bool isMicrophoneOpen = false;
}
