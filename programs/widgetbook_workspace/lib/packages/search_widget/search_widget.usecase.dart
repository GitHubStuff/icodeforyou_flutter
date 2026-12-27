// programs/widgetbook_workspace/lib/packages/search_widget/search_widget.usecase.dart
import 'dart:async' show Timer;

import 'package:material_ui/material_ui.dart';
import 'package:search_widget/search_widget.dart'
    show SearchLabels, SearchWidget;
import 'package:speech_input/speech_input.dart'
    show SpeechInputAbstract, SpeechInputError;
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const double _maxWidth = 480;
const String _defaultWords = 'blue running shoes';

/// Interactive [SearchWidget] with knobs for its labels, and for what a
/// tap on the microphone leads to.
@widgetbook.UseCase(name: 'Interactive', type: SearchWidget)
Widget buildSearchWidgetInteractive(BuildContext context) {
  final outcome = context.knobs.object.dropdown<_DictationOutcome>(
    label: 'Dictation outcome',
    options: _DictationOutcome.values,
    initialOption: _DictationOutcome.words,
    labelBuilder: (outcome) => outcome.label,
  );
  final words = context.knobs.string(
    label: 'Dictated words',
    initialValue: _defaultWords,
  );
  final labels = SearchLabels(
    hint: context.knobs.string(
      label: 'Hint',
      initialValue: 'Search',
    ),
    searchIcon: context.knobs.string(
      label: 'Magnify icon label',
      initialValue: 'Search or clear',
    ),
    startDictation: context.knobs.string(
      label: 'Idle microphone label',
      initialValue: 'Start dictation',
    ),
    stopDictation: context.knobs.string(
      label: 'Listening microphone label',
      initialValue: 'Stop dictation',
    ),
  );

  return _Stage(
    children: [
      _SearchDemo(
        // SearchWidget reads its speech input once, so a new simulation
        // needs a new widget.
        key: ValueKey((outcome, words)),
        outcome: outcome,
        words: words,
        labels: labels,
      ),
    ],
  );
}

/// One [SearchWidget] per dictation outcome; tap each microphone to see it.
@widgetbook.UseCase(name: 'Dictation Gallery', type: SearchWidget)
Widget buildSearchWidgetDictationGallery(BuildContext context) {
  return _Stage(
    children: [
      for (final outcome in _DictationOutcome.values)
        _SearchDemo(
          outcome: outcome,
          labels: SearchLabels(hint: outcome.label),
        ),
    ],
  );
}

/// [SearchWidget] filling parents of different widths.
@widgetbook.UseCase(name: 'Width Gallery', type: SearchWidget)
Widget buildSearchWidgetWidthGallery(BuildContext context) {
  return _Stage(
    children: [
      for (final width in const <double>[240, 320, _maxWidth])
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width),
          child: _SearchDemo(
            outcome: _DictationOutcome.words,
            labels: SearchLabels(hint: '${width.toInt()} wide'),
          ),
        ),
    ],
  );
}

/// What a simulated dictation session leads to.
enum _DictationOutcome {
  words('Hears words'),
  failure('Fails, can be retried'),
  unavailable('Unavailable');

  const _DictationOutcome(this.label);

  final String label;
}

/// Backdrop that supplies the `Material` ancestor and a bounded width.
final class _Stage extends StatelessWidget {
  const _Stage({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxWidth),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 24,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

/// A [SearchWidget] on simulated speech, above its last reported event.
final class _SearchDemo extends StatefulWidget {
  const _SearchDemo({
    required this.outcome,
    required this.labels,
    this.words = _defaultWords,
    super.key,
  });

  final _DictationOutcome outcome;
  final SearchLabels labels;
  final String words;

  @override
  State<_SearchDemo> createState() => _SearchDemoState();
}

final class _SearchDemoState extends State<_SearchDemo> {
  late final SpeechInputAbstract _speechInput = _SimulatedSpeechInput(
    outcome: widget.outcome,
    words: widget.words,
  );

  String _lastEvent = 'No events yet';

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        SearchWidget(
          speechInput: _speechInput,
          labels: widget.labels,
          onChanged: (text) => _report('onChanged: "$text"'),
          onSubmitted: (text) => _report('onSubmitted: "$text"'),
          onSpeechError: (error) => _report('onSpeechError: ${error.code}'),
        ),
        Text(_lastEvent, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  void _report(String event) => setState(() => _lastEvent = event);
}

/// Plays out [outcome] on a timer, so use cases never open the device's
/// microphone or ask for permission.
final class _SimulatedSpeechInput implements SpeechInputAbstract {
  _SimulatedSpeechInput({required this.outcome, required this.words});

  static const _startDelay = Duration(milliseconds: 500);
  static const _wordInterval = Duration(milliseconds: 400);

  final _DictationOutcome outcome;
  final String words;

  Timer? _timer;

  @override
  Future<void> start({
    required ValueChanged<bool> onListening,
    required ValueChanged<String> onWords,
    required ValueChanged<SpeechInputError> onError,
  }) async {
    _timer?.cancel();
    _timer = Timer(_startDelay, () {
      switch (outcome) {
        case _DictationOutcome.words:
          _speak(onListening: onListening, onWords: onWords);
        case _DictationOutcome.failure:
          onError(const SpeechInputError(code: 'error_network'));
        case _DictationOutcome.unavailable:
          onError(const SpeechInputError.unavailable());
      }
    });
  }

  @override
  Future<void> stop() async => _timer?.cancel();

  @override
  Future<void> cancel() async => _timer?.cancel();

  /// Reports a transcript that grows by one word at a time, then closes
  /// the microphone.
  void _speak({
    required ValueChanged<bool> onListening,
    required ValueChanged<String> onWords,
  }) {
    final spoken = words.split(' ');
    var count = 0;

    onListening(true);
    _timer = Timer.periodic(_wordInterval, (timer) {
      if (count == spoken.length) {
        timer.cancel();
        onListening(false);
        return;
      }
      count++;
      onWords(spoken.take(count).join(' '));
    });
  }
}
