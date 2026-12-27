// packages/expanding_textfield/lib/expanding_textfield.dart

import 'package:material_ui/material_ui.dart';

const int _minimalLines = 4;
const int _maxiumLines = 10;
const EdgeInsets _insets = EdgeInsets.symmetric(vertical: 8, horizontal: 8);

const TextStyle _defaultTextStyle = TextStyle(
  fontFamily: 'monospace',
  fontSize: 18,
  fontWeight: FontWeight.bold,
  height: 1.4,
);

InputDecoration _inputDecoration({
  required BuildContext context,
  required Color border,
  required TextStyle textStyle,
  String? labelText,
  String? hintText,
}) => InputDecoration(
  fillColor: Theme.of(context).colorScheme.surface,
  filled: true,
  enabledBorder: OutlineInputBorder(
    borderSide: BorderSide(color: border),
  ),
  focusedBorder: OutlineInputBorder(
    borderSide: BorderSide(color: border, width: 2),
  ),
  contentPadding: _insets,
  labelText: labelText,
  floatingLabelBehavior: FloatingLabelBehavior.always,
  hintText: hintText,
  hintStyle: textStyle.copyWith(
    fontWeight: FontWeight.normal,
    fontStyle: FontStyle.italic,
    color: Theme.of(context).colorScheme.onSurfaceVariant,
  ),
);

/// A multiline text field configured for code or plain-text editing that
/// expands dynamically between [minLines] and [maxLines].
///
/// Disables autocorrect, text capitalization, smart punctuation, and
/// suggestions by default, making it suitable for structured data entry.
///
/// The field shows no label and does not take focus on its own. Pass
/// [labelText] to caption it, and set [autofocus] on the one field of a
/// route that should receive the keyboard first.
class ExpandingTextField extends StatelessWidget {
  /// Creates an [ExpandingTextField].
  ///
  /// The [minLines] must be greater than or equal to 1, and [maxLines]
  /// must be greater than or equal to [minLines].
  const ExpandingTextField({
    required this.controller,
    required this.onChanged,
    this.minLines = _minimalLines,
    this.maxLines = _maxiumLines,
    this.borderColor,
    TextStyle? textStyle,
    this.keyboardType = TextInputType.multiline,
    this.labelText,
    this.hintText,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : _textStyle = textStyle ?? _defaultTextStyle,
       assert(
         (maxLines ?? double.infinity) >= minLines,
         'maxLines less than minLines',
       ),
       assert(minLines >= 1, 'minLines >= 1');

  /// Defines the keyboard focus for this widget.
  final FocusNode? focusNode;

  /// Whether this field takes focus when it is first built and nothing else
  /// in its focus scope holds it.
  ///
  /// Defaults to `false`. Enable it on at most one field per route.
  final bool autofocus;

  /// The type of keyboard to use for editing the text.
  ///
  /// Defaults to [TextInputType.multiline]. Unless [maxLines] is 1,
  /// [TextInputType.text] is treated as [TextInputType.multiline], because
  /// [TextField] rejects a plain text keyboard whose action key inserts
  /// new lines.
  final TextInputType keyboardType;

  /// Controls the text being edited.
  final TextEditingController controller;

  /// The minimum number of lines to occupy when content is short.
  final int minLines;

  /// The maximum number of lines to show before the field scrolls internally.
  final int? maxLines;

  /// Called when the user initiates a change to the text field content.
  final ValueChanged<String> onChanged;

  /// The color to use for the field's outline border.
  ///
  /// Defaults to [ColorScheme.primary] if null.
  final Color? borderColor;

  /// The text style applied to the editable text.
  final TextStyle _textStyle;

  /// Optional caption for the field, shown floating on the top border
  /// whether or not the field is empty or focused.
  ///
  /// No label is shown when this is `null`.
  final String? labelText;

  /// Optional text displayed when the text field is empty.
  final String? hintText;

  /// The [keyboardType] in a form [TextField] accepts alongside
  /// [TextInputAction.newline].
  TextInputType get _effectiveKeyboardType =>
      maxLines != 1 && keyboardType == TextInputType.text
      ? TextInputType.multiline
      : keyboardType;

  @override
  Widget build(BuildContext context) {
    final border = borderColor ?? Theme.of(context).colorScheme.primary;
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: _textStyle,
      minLines: minLines,
      maxLines: maxLines,
      keyboardType: _effectiveKeyboardType,
      focusNode: focusNode,
      autofocus: autofocus,
      textInputAction: TextInputAction.newline,
      textCapitalization: TextCapitalization.none,
      autocorrect: false,
      enableSuggestions: false,
      smartDashesType: SmartDashesType.disabled,
      smartQuotesType: SmartQuotesType.disabled,
      decoration: _inputDecoration(
        context: context,
        border: border,
        textStyle: _textStyle,
        labelText: labelText,
        hintText: hintText,
      ),
    );
  }
}
