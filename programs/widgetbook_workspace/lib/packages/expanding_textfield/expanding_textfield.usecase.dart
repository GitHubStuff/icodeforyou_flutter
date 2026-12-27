// programs/widgetbook_workspace/lib/packages/expanding_textfield/expanding_textfield.usecase.dart
import 'dart:math' as math;

import 'package:expanding_textfield/expanding_textfield.dart'
    show ExpandingTextField;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// Interactive [ExpandingTextField] with a knob for each visual parameter.
///
/// The field asserts that its maximum is not below its minimum, so the
/// maximum is raised to the minimum when the two knobs cross.
@widgetbook.UseCase(name: 'Interactive', type: ExpandingTextField)
Widget buildExpandingTextFieldInteractive(BuildContext context) {
  final minLines = context.knobs.int.slider(
    label: 'Min lines',
    initialValue: 4,
    min: 1,
    max: 10,
  );
  final maxLines = context.knobs.intOrNull.slider(
    label: 'Max lines',
    description: 'Null grows without limit. Never drops below min lines.',
    initialValue: 10,
    min: 1,
  );
  final labelText = context.knobs.stringOrNull(
    label: 'Label',
    initialValue: 'Notes',
  );
  final hintText = context.knobs.stringOrNull(
    label: 'Hint',
    initialValue: 'Type here; press Enter to add lines',
  );
  final borderColor = context.knobs.color(
    label: 'Border color',
    description: 'Starts at the primary color of the theme.',
    initialValue: Theme.of(context).colorScheme.primary,
  );
  final fontSize = context.knobs.doubleOrNull.slider(
    label: 'Font size',
    description: 'Null uses the default text style of the field.',
    min: 10,
    max: 32,
  );
  final keyboard = context.knobs.object.dropdown<_Keyboard>(
    label: 'Keyboard type',
    description: 'Visible on a device with a software keyboard.',
    options: _Keyboard.values,
    initialOption: _Keyboard.multiline,
    labelBuilder: (keyboard) => keyboard.name,
  );

  return _Stage(
    children: [
      _ControllerHost(
        builder: (controller) => ExpandingTextField(
          controller: controller,
          onChanged: (_) {},
          minLines: minLines,
          maxLines: maxLines == null ? null : math.max(minLines, maxLines),
          labelText: labelText,
          hintText: hintText,
          borderColor: borderColor,
          textStyle: fontSize == null ? null : TextStyle(fontSize: fontSize),
          keyboardType: keyboard.type,
        ),
      ),
    ],
  );
}

/// The default 4 to 10 line range at each stage of its growth: held at the
/// minimum, expanded to fit, and scrolling past the maximum.
@widgetbook.UseCase(name: 'Growth', type: ExpandingTextField)
Widget buildExpandingTextFieldGrowth(BuildContext context) {
  return _Stage(
    children: [
      for (final (caption, lineCount) in const [
        ('1 line: held at the 4 line minimum', 1),
        ('7 lines: expanded to fit', 7),
        ('14 lines: capped at 10, scrolls inside', 14),
      ])
        _Captioned(
          caption: caption,
          child: _ControllerHost(
            text: _numberedLines(lineCount),
            builder: (controller) => ExpandingTextField(
              controller: controller,
              onChanged: (_) {},
            ),
          ),
        ),
    ],
  );
}

/// Custom line ranges: a single line that grows, a fixed height, and no
/// upper limit.
@widgetbook.UseCase(name: 'Line Limits', type: ExpandingTextField)
Widget buildExpandingTextFieldLineLimits(BuildContext context) {
  return _Stage(
    children: [
      for (final (caption, minLines, maxLines, lineCount) in const [
        ('1 to 3 lines', 1, 3, 1),
        ('Fixed at 3 lines', 3, 3, 5),
        ('2 lines with no maximum', 2, null, 15),
      ])
        _Captioned(
          caption: caption,
          child: _ControllerHost(
            text: _numberedLines(lineCount),
            builder: (controller) => ExpandingTextField(
              controller: controller,
              onChanged: (_) {},
              minLines: minLines,
              maxLines: maxLines,
            ),
          ),
        ),
    ],
  );
}

/// Every combination of label and hint on an empty field. The label floats
/// on the border even though the field is empty and unfocused.
@widgetbook.UseCase(name: 'Label And Hint', type: ExpandingTextField)
Widget buildExpandingTextFieldLabelAndHint(BuildContext context) {
  return _Stage(
    children: [
      for (final (caption, labelText, hintText) in const [
        ('Neither', null, null),
        ('Label only', 'Description', null),
        ('Hint only', null, 'Describe the event'),
        ('Label and hint', 'Description', 'Describe the event'),
      ])
        _Captioned(
          caption: caption,
          child: _ControllerHost(
            builder: (controller) => ExpandingTextField(
              controller: controller,
              onChanged: (_) {},
              minLines: 2,
              labelText: labelText,
              hintText: hintText,
            ),
          ),
        ),
    ],
  );
}

/// The theme's primary border beside supplied colors. Focus a field to see
/// its border thicken in the same color.
@widgetbook.UseCase(name: 'Border Colors', type: ExpandingTextField)
Widget buildExpandingTextFieldBorderColors(BuildContext context) {
  return _Stage(
    children: [
      for (final (caption, borderColor) in const [
        ('Theme primary (default)', null),
        ('Teal', Colors.teal),
        ('Orange', Colors.orange),
        ('Red', Colors.red),
      ])
        _Captioned(
          caption: caption,
          child: _ControllerHost(
            text: _numberedLines(2),
            builder: (controller) => ExpandingTextField(
              controller: controller,
              onChanged: (_) {},
              minLines: 2,
              borderColor: borderColor,
            ),
          ),
        ),
    ],
  );
}

/// The default bold monospace style beside supplied styles. Clear a field
/// to see its hint derived from the same style.
@widgetbook.UseCase(name: 'Text Styles', type: ExpandingTextField)
Widget buildExpandingTextFieldTextStyles(BuildContext context) {
  return _Stage(
    children: [
      for (final (caption, textStyle) in const [
        ('Default: bold monospace 18', null),
        (
          'Regular monospace 14',
          TextStyle(fontFamily: 'monospace', fontSize: 14),
        ),
        ('Theme font 16', TextStyle(fontSize: 16)),
        (
          'Light 28',
          TextStyle(fontSize: 28, fontWeight: FontWeight.w300),
        ),
      ])
        _Captioned(
          caption: caption,
          child: _ControllerHost(
            text: _numberedLines(2),
            builder: (controller) => ExpandingTextField(
              controller: controller,
              onChanged: (_) {},
              minLines: 2,
              textStyle: textStyle,
              hintText: 'Hint in the same style',
            ),
          ),
        ),
    ],
  );
}

/// Autofocus on opening, then focus driven by an external [FocusNode].
@widgetbook.UseCase(name: 'Focus', type: ExpandingTextField)
Widget buildExpandingTextFieldFocus(BuildContext context) {
  return const _Stage(children: [_FocusDemo()]);
}

/// Reports what `onChanged` delivers. Typing calls it; writing to the
/// controller from code does not.
@widgetbook.UseCase(name: 'On Changed', type: ExpandingTextField)
Widget buildExpandingTextFieldOnChanged(BuildContext context) {
  return const _Stage(children: [_OnChangedDemo()]);
}

/// Returns [count] numbered lines of sample text.
String _numberedLines(int count) =>
    List.generate(count, (index) => 'line ${index + 1}').join('\n');

/// Keyboard types offered by the Interactive use case.
enum _Keyboard {
  multiline(TextInputType.multiline),
  text(TextInputType.text),
  url(TextInputType.url),
  emailAddress(TextInputType.emailAddress),
  number(TextInputType.number);

  const _Keyboard(this.type);

  final TextInputType type;
}

/// Backdrop that supplies the `Material` ancestor, a bounded width, and
/// scrolling for fields that outgrow the viewport.
final class _Stage extends StatelessWidget {
  const _Stage({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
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

/// Places [caption] above [child], clear of the field's floating label.
final class _Captioned extends StatelessWidget {
  const _Captioned({required this.caption, required this.child});

  final String caption;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        Text(caption, style: Theme.of(context).textTheme.labelLarge),
        child,
      ],
    );
  }
}

/// Owns the [TextEditingController] handed to [builder], so typed text
/// survives knob changes and the controller is disposed.
final class _ControllerHost extends StatefulWidget {
  const _ControllerHost({required this.builder, this.text = ''});

  final Widget Function(TextEditingController controller) builder;

  /// Text the controller starts with.
  final String text;

  @override
  State<_ControllerHost> createState() => _ControllerHostState();
}

final class _ControllerHostState extends State<_ControllerHost> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.text);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_controller);
}

/// Autofocused field with buttons that move focus through its [FocusNode].
final class _FocusDemo extends StatefulWidget {
  const _FocusDemo();

  @override
  State<_FocusDemo> createState() => _FocusDemoState();
}

final class _FocusDemoState extends State<_FocusDemo> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        _ControllerHost(
          builder: (controller) => ExpandingTextField(
            controller: controller,
            onChanged: (_) {},
            focusNode: _focusNode,
            autofocus: true,
            labelText: 'Autofocused',
          ),
        ),
        ListenableBuilder(
          listenable: _focusNode,
          builder: (context, _) => Text(
            _focusNode.hasFocus ? 'Focused' : 'Not focused',
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton(
              onPressed: _focusNode.requestFocus,
              child: const Text('Focus'),
            ),
            OutlinedButton(
              onPressed: _focusNode.unfocus,
              child: const Text('Unfocus'),
            ),
          ],
        ),
      ],
    );
  }
}

/// Field that displays each value its `onChanged` callback delivers.
final class _OnChangedDemo extends StatefulWidget {
  const _OnChangedDemo();

  @override
  State<_OnChangedDemo> createState() => _OnChangedDemoState();
}

final class _OnChangedDemoState extends State<_OnChangedDemo> {
  final TextEditingController _controller = TextEditingController();

  int _callCount = 0;
  String _lastValue = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() {
      _callCount++;
      _lastValue = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        ExpandingTextField(
          controller: _controller,
          onChanged: _onChanged,
          labelText: 'Editor',
          hintText: 'Type here',
        ),
        Text('Calls: $_callCount'),
        Text('Last value: "$_lastValue"'),
        OutlinedButton(
          onPressed: () => _controller.text = _numberedLines(6),
          child: const Text('Write 6 lines from code'),
        ),
      ],
    );
  }
}
