// packages/speech_input/test/src/speech_input_test.dart
import 'package:flutter/services.dart' show MissingPluginException;
import 'package:flutter_test/flutter_test.dart';
import 'package:speech_input/speech_input.dart';
import 'package:speech_to_text/speech_to_text.dart'
    show ListenFailedException, ListenMode, SpeechToText;

import 'speech_to_text_mock.dart';

/// Records everything one session reports.
final class _Recorder {
  final List<bool> listening = [];
  final List<String> words = [];
  final List<SpeechInputError> errors = [];

  Future<void> startOn(SpeechInputAbstract speechInput) => speechInput.start(
    onListening: listening.add,
    onWords: words.add,
    onError: errors.add,
  );
}

void main() {
  late SpeechToTextMock plugin;
  late SpeechInput speechInput;
  late _Recorder session;

  setUp(() {
    plugin = SpeechToTextMock();
    speechInput = SpeechInput(speechToText: plugin);
    session = _Recorder();
  });

  test('uses the shared plugin instance by default', () {
    expect(SpeechInput(), isA<SpeechInputAbstract>());
  });

  group('start', () {
    test('ends the previous plugin session before listening', () async {
      await session.startOn(speechInput);

      expect(plugin.calls, ['initialize', 'cancel', 'listen']);
      expect(plugin.listenOptions!.listenMode, ListenMode.search);
      expect(plugin.listenOptions!.cancelOnError, isTrue);
    });

    test('reports the microphone opening and closing once each', () async {
      await session.startOn(speechInput);
      plugin
        ..report(SpeechToText.listeningStatus)
        ..report(SpeechToText.listeningStatus)
        ..report(SpeechToText.notListeningStatus)
        ..report(SpeechToText.doneStatus);

      expect(session.listening, [true, false]);
    });

    test('ignores a closing status left over from before it', () async {
      await session.startOn(speechInput);
      plugin.report(SpeechToText.notListeningStatus);

      expect(session.listening, isEmpty);
    });

    test('forwards words, including after the microphone closes', () async {
      await session.startOn(speechInput);
      plugin
        ..report(SpeechToText.listeningStatus)
        ..hear('blue')
        ..report(SpeechToText.notListeningStatus)
        ..hear('blue shoes');

      expect(session.words, ['blue', 'blue shoes']);
    });

    test('ends the session in progress', () async {
      final next = _Recorder();
      await session.startOn(speechInput);
      plugin.report(SpeechToText.listeningStatus);
      await next.startOn(speechInput);
      plugin.hear('for the next session');

      expect(session.listening, [true, false]);
      expect(session.words, isEmpty);
      expect(next.words, ['for the next session']);
    });
  });

  group('errors', () {
    test('reports unavailable when permission is denied', () async {
      plugin.isInitialized = false;
      await session.startOn(speechInput);

      expect(session.errors.single.isUnavailable, isTrue);
      expect(plugin.calls, ['initialize']);
    });

    test('reports unavailable when the platform has no plugin', () async {
      plugin.initializeException = MissingPluginException();
      await session.startOn(speechInput);

      expect(session.errors.single.isUnavailable, isTrue);
    });

    test('reports the message when listening fails to start', () async {
      plugin.listenException = ListenFailedException('microphone busy');
      await session.startOn(speechInput);

      expect(session.errors.single.code, 'microphone busy');
      expect(session.errors.single.isUnavailable, isFalse);
    });

    test('has a code when the failure has no message', () async {
      plugin.listenException = ListenFailedException(null);
      await session.startOn(speechInput);

      expect(session.errors.single.code, 'error_listen_failed');
    });

    test('a permanent error ends the session', () async {
      await session.startOn(speechInput);
      plugin
        ..fail('error_network', isPermanent: true)
        ..fail('error_network', isPermanent: true)
        ..hear('too late');

      expect(
        session.errors.single.toString(),
        'SpeechInputError(error_network)',
      );
      expect(session.words, isEmpty);
    });

    test('a transient error does not', () async {
      await session.startOn(speechInput);
      plugin
        ..fail('error_retry', isPermanent: false)
        ..hear('still here');

      expect(session.errors, isEmpty);
      expect(session.words, ['still here']);
    });
  });

  group('stop', () {
    test('closes the microphone and keeps the session', () async {
      await session.startOn(speechInput);
      await speechInput.stop();
      plugin.hear('last words');

      expect(plugin.calls.last, 'stop');
      expect(session.words, ['last words']);
    });

    test('does nothing without a session', () async {
      await speechInput.stop();

      expect(plugin.calls, isEmpty);
    });
  });

  group('cancel', () {
    test('discards everything that follows', () async {
      await session.startOn(speechInput);
      await speechInput.cancel();
      plugin
        ..hear('too late')
        ..report(SpeechToText.listeningStatus)
        ..fail('error_client', isPermanent: true);

      expect(session.words, isEmpty);
      expect(session.listening, isEmpty);
      expect(session.errors, isEmpty);
    });

    test('does nothing without a session', () async {
      await speechInput.cancel();

      expect(plugin.calls, isEmpty);
    });

    test('while preparing prevents listening', () async {
      final starting = session.startOn(speechInput);
      await speechInput.cancel();
      await starting;

      expect(plugin.calls, isNot(contains('listen')));
    });

    test('while preparing suppresses the unavailable error', () async {
      plugin.isInitialized = false;
      final starting = session.startOn(speechInput);
      await speechInput.cancel();
      await starting;

      expect(session.errors, isEmpty);
    });

    test('while the microphone opens closes it again', () async {
      plugin.duringListen = speechInput.cancel;
      await session.startOn(speechInput);

      expect(plugin.calls, [
        'initialize',
        'cancel',
        'listen',
        'cancel',
        'cancel',
      ]);
    });
  });
}
