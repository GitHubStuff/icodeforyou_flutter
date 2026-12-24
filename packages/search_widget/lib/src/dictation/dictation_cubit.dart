// packages/search_widget/lib/src/dictation/dictation_cubit.dart
import 'package:flutter/foundation.dart' show ValueChanged;
import 'package:flutter_bloc/flutter_bloc.dart' show Cubit;
import 'package:search_widget/src/dictation/dictation_status.dart' show DictationStatus;
import 'package:speech_input/speech_input.dart' show SpeechInputAbstract, SpeechInputError;

/// Runs dictation sessions and appends what is heard to existing text.
final class DictationCubit extends Cubit<DictationStatus> {
  /// Creates an idle cubit.
  ///
  /// [onText] receives the existing text with the dictated words appended.
  DictationCubit({
    required this._speechInput,
    required this._onText,
    required this._onError,
  }) : super(DictationStatus.idle);

  final SpeechInputAbstract _speechInput;
  final ValueChanged<String> _onText;
  final ValueChanged<SpeechInputError> _onError;

  String _existingText = '';

  /// Outlives [DictationStatus.listening], because the last words arrive
  /// after the microphone closes.
  bool _isAcceptingWords = false;

  /// Starts dictation after [existingText], or stops it if in progress.
  Future<void> toggle({required String existingText}) => switch (state) {
    DictationStatus.idle => _start(existingText),
    DictationStatus.starting => cancel(),
    DictationStatus.listening => _stop(),
    DictationStatus.unavailable => Future.value(),
  };

  /// Ends dictation and ignores any words still to come.
  Future<void> cancel() async {
    _isAcceptingWords = false;
    if (!state.isActive) return;
    emit(DictationStatus.idle);
    await _speechInput.cancel();
  }

  @override
  Future<void> close() async {
    await cancel();
    return super.close();
  }

  Future<void> _start(String existingText) {
    _existingText = existingText.trimRight();
    _isAcceptingWords = true;
    emit(DictationStatus.starting);
    return _speechInput.start(
      onListening: (isListening) {
        if (!state.isActive) return;
        emit(isListening ? DictationStatus.listening : DictationStatus.idle);
      },
      onWords: _append,
      onError: _fail,
    );
  }

  Future<void> _stop() {
    emit(DictationStatus.idle);
    return _speechInput.stop();
  }

  void _append(String words) {
    if (!_isAcceptingWords || words.isEmpty) return;
    _onText(_existingText.isEmpty ? words : '$_existingText $words');
  }

  void _fail(SpeechInputError error) {
    if (isClosed) return;
    emit(
      error.isUnavailable ? DictationStatus.unavailable : DictationStatus.idle,
    );
    _onError(error);
  }
}
