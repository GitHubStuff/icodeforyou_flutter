// programs/widgetbook_workspace/lib/packages/popover_toast/popover_toast.usecase.dart

import 'dart:async' show unawaited;

import 'package:haptic_intensity/haptic_intensity.dart' show HapticIntensity;
import 'package:material_ui/material_ui.dart';
import 'package:popover_toast/popover_toast.dart' show PopoverToast;
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// The places on the screen offered by the knob.
const Map<String, Alignment> _alignments = {
  'Top': Alignment.topCenter,
  'Center': Alignment.center,
  'Bottom': Alignment.bottomCenter,
};

/// Long enough to read a question and answer it.
const Duration _questionDuration = Duration(seconds: 10);

/// A toast with knobs for every option of [PopoverToast.show].
@widgetbook.UseCase(name: 'Interactive', type: PopoverToast)
Widget buildPopoverToastInteractive(BuildContext context) {
  final message = context.knobs.string(label: 'Message', initialValue: 'Saved');
  final milliseconds = context.knobs.int.slider(
    label: 'Duration (ms)',
    initialValue: PopoverToast.defaultDuration.inMilliseconds,
    min: 250,
    max: 5000,
  );
  final isDismissible = context.knobs.boolean(
    label: 'Barrier dismissible',
    initialValue: true,
  );
  final alignment = context.knobs.object.dropdown<String>(
    label: 'Alignment',
    options: _alignments.keys.toList(),
    initialOption: 'Center',
  );
  final barrierColor = context.knobs.color(
    label: 'Barrier color',
    initialValue: PopoverToast.defaultBarrierColor,
  );
  final haptic = context.knobs.object.dropdown<HapticIntensity>(
    label: 'Haptic',
    options: HapticIntensity.values,
    initialOption: HapticIntensity.lightImpact,
    labelBuilder: (haptic) => haptic.name,
  );

  return Material(
    child: Center(
      child: FilledButton(
        onPressed: () => unawaited(
          PopoverToast.show<void>(
            context,
            duration: Duration(milliseconds: milliseconds),
            barrierDismissible: isDismissible,
            alignment: _alignments[alignment]!,
            barrierColor: barrierColor,
            haptic: haptic,
            child: _ToastCard(child: Text(message)),
          ),
        ),
        child: const Text('Show toast'),
      ),
    ),
  );
}

/// A toast that asks a question and hands back the answer.
@widgetbook.UseCase(name: 'Returned Value', type: PopoverToast)
Widget buildPopoverToastReturnedValue(BuildContext context) =>
    const Material(child: Center(child: _QuestionDemo()));

/// Shows the value that [PopoverToast.show] completed with.
class _QuestionDemo extends StatefulWidget {
  const new();

  @override
  State<_QuestionDemo> createState() => _QuestionDemoState();
}

class _QuestionDemoState extends State<_QuestionDemo> {
  String _answer = 'Not asked yet';

  Future<void> _ask() async {
    final answer = await PopoverToast.show<bool>(
      context,
      duration: _questionDuration,
      child: const _Question(),
    );
    if (!mounted) return;
    setState(() => _answer = 'Completed with $answer');
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      FilledButton(onPressed: _ask, child: const Text('Ask')),
      Text(_answer),
      const Text(
        'Tap outside the question, or wait, to get null.',
        textAlign: TextAlign.center,
      ),
    ],
  );
}

/// A yes or no question that pops its route with the answer.
class _Question extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => _ToastCard(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        const Text('Keep the changes?'),
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('No'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Yes'),
            ),
          ],
        ),
      ],
    ),
  );
}

/// The card on which a toast shows its [child].
class _ToastCard extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.all(24),
    child: Padding(padding: const EdgeInsets.all(24), child: child),
  );
}
