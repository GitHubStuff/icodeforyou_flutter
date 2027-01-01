// programs/widgetbook_workspace/lib/packages/speech_input/speech_input_abstract.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:speech_input/speech_input.dart' show SpeechInputAbstract;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/speech_input/class_stage.dart'
    show ClassStage, FactCard;
import 'package:widgetbook_workspace/packages/speech_input/simulated_speech_input.dart'
    show SimulatedSpeechInput;

/// The [SpeechInputAbstract] contract, played out by a simulation that
/// needs no microphone.
@widgetbook.UseCase(name: 'Simulated', type: SpeechInputAbstract)
Widget buildSpeechInputAbstractSimulated(BuildContext context) =>
    const _SimulationDemo();

class _SimulationDemo extends StatefulWidget {
  const new();

  @override
  State<_SimulationDemo> createState() => _SimulationDemoState();
}

class _SimulationDemoState extends State<_SimulationDemo> {
  final SpeechInputAbstract _speechInput = SimulatedSpeechInput(
    words: 'Hello world',
  );

  bool _isListening = false;
  String _words = '';

  Future<void> _start() => _speechInput.start(
    onListening: (isListening) => setState(() => _isListening = isListening),
    onWords: (words) => setState(() => _words = words),
    onError: (_) => setState(() => _isListening = false),
  );

  Future<void> _cancel() async {
    await _speechInput.cancel();
    if (!mounted) return;
    setState(() {
      _isListening = false;
      _words = '';
    });
  }

  @override
  Widget build(BuildContext context) => ClassStage(
    children: [
      FactCard(
        title: 'Reported by the callbacks',
        facts: {'onListening': _isListening, 'onWords': _words},
      ),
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
