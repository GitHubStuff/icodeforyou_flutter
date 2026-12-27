// packages/search_widget/lib/src/fields/material_search_field.dart
import 'package:material_ui/material_ui.dart';
import 'package:search_widget/src/dictation/dictation_status.dart' show DictationStatus;
import 'package:search_widget/src/fields/search_field.dart' show SearchField;

/// The Material look. Needs a [Material] ancestor.
final class MaterialSearchField extends SearchField {
  // coverage:ignore-start
  /// Creates a Material search field.
  const MaterialSearchField({
    required super.controller,
    required super.focusNode,
    required super.labels,
    required super.status,
    required super.onChanged,
    required super.onSubmitted,
    required super.onSearchIconTap,
    required super.onMicrophoneTap,
    super.key,
  });
  // coverage:ignore-end

  static const _border = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(28)),
  );

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      textInputAction: TextInputAction.search,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        hintText: labels.hint,
        filled: true,
        border: _border,
        prefixIcon: IconButton(
          tooltip: labels.searchIcon,
          onPressed: onSearchIconTap,
          icon: const Icon(Icons.search),
        ),
        suffixIcon: IconButton(
          tooltip: microphoneLabel,
          onPressed: microphoneAction,
          color: _microphoneColor(context),
          icon: Icon(_microphoneIcon),
        ),
      ),
    );
  }

  IconData get _microphoneIcon => switch (status) {
    DictationStatus.idle || DictationStatus.starting => Icons.mic_none,
    DictationStatus.listening => Icons.mic,
    DictationStatus.unavailable => Icons.mic_off,
  };

  Color? _microphoneColor(BuildContext context) =>
      status == DictationStatus.listening
      ? Theme.of(context).colorScheme.primary
      : null;
}
