// programs/widgetbook_workspace/lib/packages/sequenced_animations/sequence_stage.dart

import 'package:material_ui/material_ui.dart';

/// Backdrop shared by the `sequenced_animations` use cases: an animation, a
/// button that plays it again, and a list of the callbacks it made.
class SequenceStage extends StatefulWidget {
  /// Creates a stage for the animation built by [builder].
  const new({required this.builder, super.key});

  /// Builds the animation.
  ///
  /// The key changes with every replay, so give it to the animation. Call
  /// the function with the name of a callback to add it to the list.
  final Widget Function(Key replayKey, ValueChanged<String> onEvent) builder;

  @override
  State<SequenceStage> createState() => _SequenceStageState();
}

class _SequenceStageState extends State<SequenceStage> {
  static const double _stageSize = 280;

  /// Listened to only by the list of callbacks: rebuilding the animation from
  /// inside its own callback would call the next one during the build.
  final ValueNotifier<List<String>> _events = ValueNotifier(const []);

  int _plays = 0;

  @override
  void dispose() {
    _events.dispose();
    super.dispose();
  }

  void _replay() {
    _events.value = const [];
    setState(() => _plays++);
  }

  void _addEvent(String event) => _events.value = [..._events.value, event];

  @override
  Widget build(BuildContext context) => Material(
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            SizedBox.square(
              dimension: _stageSize,
              child: Center(child: widget.builder(ValueKey(_plays), _addEvent)),
            ),
            FilledButton(onPressed: _replay, child: const Text('Replay')),
            ValueListenableBuilder<List<String>>(
              valueListenable: _events,
              builder: (context, events, _) => Text(
                events.isEmpty ? 'No callbacks yet' : events.join(', '),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// The picture that the use cases animate.
class SequenceSample extends StatelessWidget {
  /// Creates the picture.
  const new({super.key});

  @override
  Widget build(BuildContext context) => const FlutterLogo(size: 120);
}
