// programs/widgetbook_workspace/lib/packages/length_colored_border_field/length_colored_border_field.usecase.dart

import 'package:length_colored_border_field/length_colored_border_field.dart'
    show ColorPoint, ColorPointRamp, LengthColoredBorderField;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// Red from 0 characters, orange from 5, green from 10.
final ColorPointRamp _ramp = ColorPointRamp(const [
  ColorPoint(point: 0, color: Colors.red),
  ColorPoint(point: 5, color: Colors.orange),
  ColorPoint(point: 10, color: Colors.green),
]);

/// An editable field with knobs for the limit and the text size.
@widgetbook.UseCase(name: 'Interactive', type: LengthColoredBorderField)
Widget buildLengthColoredBorderFieldInteractive(BuildContext context) {
  final hasLimit = context.knobs.boolean(
    label: 'Limit length',
    initialValue: true,
  );
  final maxLength = context.knobs.int.slider(
    label: 'Max length',
    initialValue: 15,
    min: 1,
    max: 30,
  );
  final fontSize = context.knobs.double.slider(
    label: 'Font size',
    initialValue: 16,
    min: 12,
    max: 32,
  );

  return _Stage(
    hint:
        'Type to change the border: red, orange from 5 characters, green '
        'from 10.',
    children: [
      LengthColoredBorderField(
        ramp: _ramp,
        maxLength: hasLimit ? maxLength : null,
        style: TextStyle(fontSize: fontSize),
      ),
    ],
  );
}

/// One field on each side of every threshold.
@widgetbook.UseCase(name: 'Color ramp', type: LengthColoredBorderField)
Widget buildLengthColoredBorderFieldColorRamp(BuildContext context) {
  return _Stage(
    hint: 'The color changes at 5 and at 10 characters.',
    children: [
      for (final text in const ['', 'Four', 'Fiver', 'Nine char', 'Ten chars!'])
        _PrefilledField(text: text, maxLength: 15),
    ],
  );
}

/// No limit, so no counter.
@widgetbook.UseCase(name: 'Without limit', type: LengthColoredBorderField)
Widget buildLengthColoredBorderFieldWithoutLimit(BuildContext context) {
  return _Stage(
    hint: 'Without a maxLength there is no counter and no cap.',
    children: [LengthColoredBorderField(ramp: _ramp)],
  );
}

/// Emoji, each of which counts as one character.
@widgetbook.UseCase(name: 'Emoji', type: LengthColoredBorderField)
Widget buildLengthColoredBorderFieldEmoji(BuildContext context) {
  return const _Stage(
    hint: 'Four emoji count as four, so the border is still red.',
    children: [_PrefilledField(text: '👍🎉🇳🇱👨‍👩‍👧', maxLength: 5)],
  );
}

/// A field driven from outside through a caller-owned controller.
@widgetbook.UseCase(name: 'Caller controller', type: LengthColoredBorderField)
Widget buildLengthColoredBorderFieldCallerController(BuildContext context) {
  return const _Stage(
    hint: 'The buttons change the text through the controller.',
    children: [_ControlledField()],
  );
}

/// Backdrop that supplies the `Material` ancestor and a bounded width.
class _Stage extends StatelessWidget {
  const _Stage({required this.hint, required this.children});

  final String hint;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 24,
              children: [Text(hint), ...children],
            ),
          ),
        ),
      ),
    );
  }
}

/// A field that starts with [text].
class _PrefilledField extends StatefulWidget {
  const _PrefilledField({required this.text, required this.maxLength});

  final String text;

  final int maxLength;

  @override
  State<_PrefilledField> createState() => _PrefilledFieldState();
}

class _PrefilledFieldState extends State<_PrefilledField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.text,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LengthColoredBorderField(
      ramp: _ramp,
      controller: _controller,
      maxLength: widget.maxLength,
    );
  }
}

/// A field with buttons that add to its text and clear it.
class _ControlledField extends StatefulWidget {
  const _ControlledField();

  @override
  State<_ControlledField> createState() => _ControlledFieldState();
}

class _ControlledFieldState extends State<_ControlledField> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addCharacter() => _controller.text += 'a';

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        LengthColoredBorderField(ramp: _ramp, controller: _controller),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            FilledButton(
              onPressed: _addCharacter,
              child: const Text('Add a character'),
            ),
            OutlinedButton(
              onPressed: _controller.clear,
              child: const Text('Clear'),
            ),
          ],
        ),
      ],
    );
  }
}
