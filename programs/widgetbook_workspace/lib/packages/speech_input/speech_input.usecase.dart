// programs/widgetbook_workspace/lib/packages/speech_input/speech_input.usecase.dart

import 'dart:async' show unawaited;

import 'package:material_ui/material_ui.dart';
import 'package:speech_input/speech_input.dart'
    show SpeechInput, SpeechInputAbstract, SpeechInputError;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// [SpeechInput] on the device's own microphone.
///
/// Start asks for permission the first time. Nothing is recorded before
/// that, and closing the use case ends the session.
@widgetbook.UseCase(name: 'Live', type: SpeechInput)
Widget buildSpeechInputLive(BuildContext context) =>
    const _Stage(children: [_DictationDemo()]);

/// The two kinds of [SpeechInputError] and what each one means.
@widgetbook.UseCase(name: 'Kinds', type: SpeechInputError)
Widget buildSpeechInputErrorKinds(BuildContext context) => const _Stage(
  children: [
    _ErrorCard(
      title: 'The session failed; another may be started',
      error: SpeechInputError(code: 'error_network'),
    ),
    _ErrorCard(
      title: 'The device cannot dictate; do not try again',
      error: SpeechInputError.unavailable(),
    ),
  ],
);

/// Starts and ends sessions, and shows what each callback reported last.
class _DictationDemo extends StatefulWidget {
  const new();

  @override
  State<_DictationDemo> createState() => _DictationDemoState();
}

class _DictationDemoState extends State<_DictationDemo> {
  final SpeechInputAbstract _speechInput = SpeechInput();

  bool _isListening = false;
  String _words = '';
  SpeechInputError? _error;

  @override
  void dispose() {
    unawaited(_speechInput.cancel());
    super.dispose();
  }

  Future<void> _start() async {
    setState(() {
      _words = '';
      _error = null;
    });
    await _speechInput.start(
      onListening: (isListening) => _update(() => _isListening = isListening),
      onWords: (words) => _update(() => _words = words),
      onError: (error) => _update(() {
        _isListening = false;
        _error = error;
      }),
    );
  }

  Future<void> _cancel() async {
    await _speechInput.cancel();
    // No callback follows a cancel, so the display is reset here.
    _update(() {
      _isListening = false;
      _words = '';
    });
  }

  void _update(VoidCallback change) {
    if (mounted) setState(change);
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      Icon(_isListening ? Icons.mic : Icons.mic_off, size: 48),
      Text(_words.isEmpty ? 'No words yet' : _words),
      Text('Error: ${_error?.code ?? 'none'}'),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          FilledButton(onPressed: _start, child: const Text('start')),
          FilledButton.tonal(
            onPressed: _isListening ? _speechInput.stop : null,
            child: const Text('stop'),
          ),
          OutlinedButton(
            onPressed: _isListening ? _cancel : null,
            child: const Text('cancel'),
          ),
        ],
      ),
    ],
  );
}

/// The members of [error] under a [title].
class _ErrorCard extends StatelessWidget {
  const new({required this.title, required this.error});

  final String title;
  final SpeechInputError error;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      title: Text(title),
      subtitle: Text(
        'code: ${error.code}\n'
        'isUnavailable: ${error.isUnavailable}',
      ),
    ),
  );
}

/// Scrolling backdrop that supplies the [Material] ancestor and a bounded
/// width.
class _Stage extends StatelessWidget {
  const new({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: children,
          ),
        ),
      ),
    ),
  );
}
