// packages/search_widget/test/src/search_widget_test.dart
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:search_widget/search_widget.dart';
import 'package:search_widget/src/fields/cupertino_search_field.dart'
    show CupertinoSearchField;
import 'package:search_widget/src/fields/material_search_field.dart'
    show MaterialSearchField;
import 'package:search_widget/src/fields/search_field.dart' show SearchField;
import 'package:speech_input/speech_input.dart' show SpeechInputError;

import 'util/speech_input_mock.dart';

const _bothLooks = TargetPlatformVariant({
  TargetPlatform.iOS,
  TargetPlatform.android,
});

bool get _isApple => defaultTargetPlatform == TargetPlatform.iOS;

Finder get _searchIcon =>
    find.byIcon(_isApple ? CupertinoIcons.search : Icons.search);
Finder get _idleMicrophone =>
    find.byIcon(_isApple ? CupertinoIcons.mic : Icons.mic_none);
Finder get _openMicrophone =>
    find.byIcon(_isApple ? CupertinoIcons.mic_fill : Icons.mic);
Finder get _disabledMicrophone =>
    find.byIcon(_isApple ? CupertinoIcons.mic_slash : Icons.mic_off);
Finder get _field => find.byType(EditableText);

void main() {
  late SpeechInputMock speechInput;
  late List<String> changes;
  late List<String> submissions;
  late List<SpeechInputError> errors;

  setUp(() {
    speechInput = SpeechInputMock();
    changes = [];
    submissions = [];
    errors = [];
  });

  Future<void> pumpSearch(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SearchWidget(
          speechInput: speechInput,
          onChanged: changes.add,
          onSubmitted: submissions.add,
          onSpeechError: errors.add,
        ),
      ),
    ),
  );

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pump();
  }

  Future<void> dictate(WidgetTester tester, String words) async {
    await tap(tester, _idleMicrophone);
    speechInput
      ..onListening(true)
      ..onWords(words);
    await tester.pump();
  }

  String textOf(WidgetTester tester) =>
      tester.widget<EditableText>(_field).controller.text;

  testWidgets(
    'looks Cupertino on Apple platforms',
    (tester) async {
      await pumpSearch(tester);

      expect(find.byType(CupertinoSearchField), findsOneWidget);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
  );

  testWidgets('looks Material elsewhere', (tester) async {
    await pumpSearch(tester);

    expect(find.byType(MaterialSearchField), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('fills the width less 8 points a side', (tester) async {
    await pumpSearch(tester);

    final field = tester.getRect(
      find.byWidgetPredicate((widget) => widget is SearchField),
    );
    final screen = tester.getRect(find.byType(Scaffold));
    expect(field.left, screen.left + 8);
    expect(field.right, screen.right - 8);
  }, variant: _bothLooks);

  testWidgets('opens the keyboard when tapped, not before', (tester) async {
    await pumpSearch(tester);
    expect(tester.testTextInput.isVisible, isFalse);

    await tap(tester, _field);
    expect(tester.testTextInput.isVisible, isTrue);
  }, variant: _bothLooks);

  testWidgets('reports typed and submitted text', (tester) async {
    await pumpSearch(tester);
    await tester.enterText(_field, 'blue');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();

    expect(changes, ['blue']);
    expect(submissions, ['blue']);
  }, variant: _bothLooks);

  group('magnify icon', () {
    testWidgets('opens the keyboard on an empty inactive field', (
      tester,
    ) async {
      await pumpSearch(tester);
      await tap(tester, _searchIcon);

      expect(tester.testTextInput.isVisible, isTrue);
      expect(changes, isEmpty);
    }, variant: _bothLooks);

    testWidgets('closes the keyboard on an empty active field', (tester) async {
      await pumpSearch(tester);
      await tap(tester, _field);
      await tap(tester, _searchIcon);

      expect(tester.testTextInput.isVisible, isFalse);
      expect(changes, isEmpty);
    }, variant: _bothLooks);

    testWidgets('clears, ends dictation and closes the keyboard', (
      tester,
    ) async {
      await pumpSearch(tester);
      await dictate(tester, 'blue');
      await tap(tester, _searchIcon);

      expect(textOf(tester), isEmpty);
      expect(changes, ['blue', '']);
      expect(speechInput.calls, ['start', 'cancel']);
      expect(_idleMicrophone, findsOneWidget);
      expect(tester.testTextInput.isVisible, isFalse);
    }, variant: _bothLooks);
  });

  group('microphone icon', () {
    testWidgets('opens the keyboard and appends dictation', (tester) async {
      await pumpSearch(tester);
      await tester.enterText(_field, 'blue');
      await dictate(tester, 'shoes');

      expect(tester.testTextInput.isVisible, isTrue);
      expect(_openMicrophone, findsOneWidget);
      expect(textOf(tester), 'blue shoes');
      expect(changes, ['blue', 'blue shoes']);
    }, variant: _bothLooks);

    testWidgets('reopens a keyboard hidden without losing focus', (
      tester,
    ) async {
      await pumpSearch(tester);
      await tap(tester, _field);
      tester.testTextInput.hide();
      await tap(tester, _idleMicrophone);

      expect(tester.testTextInput.isVisible, isTrue);
    }, variant: _bothLooks);

    testWidgets('stops dictation and keeps the text', (tester) async {
      await pumpSearch(tester);
      await dictate(tester, 'blue');
      await tap(tester, _openMicrophone);

      expect(speechInput.calls, ['start', 'stop']);
      expect(textOf(tester), 'blue');
      expect(_idleMicrophone, findsOneWidget);
    }, variant: _bothLooks);

    testWidgets('is disabled once dictation is unavailable', (tester) async {
      await pumpSearch(tester);
      await tap(tester, _idleMicrophone);
      speechInput.onError(const SpeechInputError.unavailable());
      await tester.pump();
      await tap(tester, _disabledMicrophone);

      expect(errors.single.isUnavailable, isTrue);
      expect(speechInput.calls, ['start']);
    }, variant: _bothLooks);
  });

  testWidgets('typing ends dictation and keeps what was typed', (tester) async {
    await pumpSearch(tester);
    await dictate(tester, 'blue');
    await tester.enterText(_field, 'blue s');
    speechInput.onWords('blue shoes');
    await tester.pump();

    expect(speechInput.calls, ['start', 'cancel']);
    expect(textOf(tester), 'blue s');
  }, variant: _bothLooks);

  testWidgets('removing the widget ends dictation', (tester) async {
    await pumpSearch(tester);
    await dictate(tester, 'blue');
    await tester.pumpWidget(const SizedBox());

    expect(speechInput.calls, ['start', 'cancel']);
  }, variant: _bothLooks);

  testWidgets('works without callbacks', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SearchWidget(speechInput: speechInput)),
      ),
    );
    await dictate(tester, 'blue');
    await tester.enterText(_field, 'red');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tap(tester, _searchIcon);
    await tap(tester, _idleMicrophone);
    speechInput.onError(const SpeechInputError(code: 'error_network'));
    await tester.pump();

    expect(textOf(tester), isEmpty);
  }, variant: _bothLooks);
}
