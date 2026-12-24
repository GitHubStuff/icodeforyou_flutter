// packages/search_widget/test/src/dictation/dictation_cubit_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:search_widget/src/dictation/dictation_cubit.dart' show DictationCubit;
import 'package:search_widget/src/dictation/dictation_status.dart' show DictationStatus;
import 'package:speech_input/speech_input.dart' show SpeechInputError;

import '../util/speech_input_mock.dart';

void main() {
  late SpeechInputMock speechInput;
  late List<String> texts;
  late List<SpeechInputError> errors;
  late DictationCubit cubit;

  setUp(() {
    speechInput = SpeechInputMock();
    texts = [];
    errors = [];
    cubit = DictationCubit(
      speechInput: speechInput,
      onText: texts.add,
      onError: errors.add,
    );
  });

  tearDown(() => cubit.close());

  Future<void> listen({String existingText = ''}) async {
    await cubit.toggle(existingText: existingText);
    speechInput.onListening(true);
  }

  test('starts idle', () {
    expect(cubit.state, DictationStatus.idle);
  });

  test('is listening only once the microphone opens', () async {
    await cubit.toggle(existingText: '');
    expect(cubit.state, DictationStatus.starting);

    speechInput.onListening(true);
    expect(cubit.state, DictationStatus.listening);
  });

  test('is idle when the platform closes the microphone', () async {
    await listen();
    speechInput.onListening(false);

    expect(cubit.state, DictationStatus.idle);
  });

  test('replaces an empty text with each result', () async {
    await listen();
    speechInput
      ..onWords('blue')
      ..onWords('blue shoes');

    expect(texts, ['blue', 'blue shoes']);
  });

  test('appends to existing text with a single space', () async {
    await listen(existingText: 'blue ');
    speechInput
      ..onWords('')
      ..onWords('shoes');

    expect(texts, ['blue shoes']);
  });

  test('toggling while listening stops and keeps the last words', () async {
    await listen();
    await cubit.toggle(existingText: 'blue');
    speechInput.onWords('blue shoes');

    expect(cubit.state, DictationStatus.idle);
    expect(speechInput.calls, ['start', 'stop']);
    expect(texts, ['blue shoes']);
  });

  test('toggling while starting cancels', () async {
    await cubit.toggle(existingText: '');
    await cubit.toggle(existingText: '');
    speechInput.onListening(true);

    expect(cubit.state, DictationStatus.idle);
    expect(speechInput.calls, ['start', 'cancel']);
  });

  test('cancel ignores the words that follow', () async {
    await listen();
    await cubit.cancel();
    speechInput.onWords('too late');

    expect(texts, isEmpty);
  });

  test('cancel after stop leaves other sessions alone', () async {
    await listen();
    await cubit.toggle(existingText: '');
    await cubit.cancel();
    speechInput.onWords('too late');

    expect(speechInput.calls, ['start', 'stop']);
    expect(texts, isEmpty);
  });

  test('a failure returns to idle and can be retried', () async {
    await listen();
    speechInput.onError(const SpeechInputError(code: 'error_network'));
    expect(cubit.state, DictationStatus.idle);
    expect(errors.single.code, 'error_network');

    await cubit.toggle(existingText: '');
    expect(cubit.state, DictationStatus.starting);
  });

  test('stays unavailable once the device cannot dictate', () async {
    await cubit.toggle(existingText: '');
    speechInput.onError(const SpeechInputError.unavailable());
    await cubit.toggle(existingText: '');

    expect(cubit.state, DictationStatus.unavailable);
    expect(errors, hasLength(1));
    expect(speechInput.calls, ['start']);
  });

  test('close cancels and ignores later events', () async {
    await listen();
    await cubit.close();
    speechInput
      ..onListening(false)
      ..onWords('too late')
      ..onError(const SpeechInputError(code: 'error_client'));

    expect(speechInput.calls, ['start', 'cancel']);
    expect(texts, isEmpty);
    expect(errors, isEmpty);
  });
}
