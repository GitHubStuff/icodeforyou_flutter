// packages/search_widget/lib/src/fields/search_field.dart
import 'package:flutter/widgets.dart';
import 'package:search_widget/src/dictation/dictation_status.dart' show DictationStatus;
import 'package:search_widget/src/search_labels.dart' show SearchLabels;

/// The contract of a platform's search field: it draws and forwards events,
/// and holds no state of its own.
abstract class SearchField extends StatelessWidget {
  // coverage:ignore-start
  /// Creates a search field.
  const SearchField({
    required this.controller,
    required this.focusNode,
    required this.labels,
    required this.status,
    required this.onChanged,
    required this.onSubmitted,
    required this.onSearchIconTap,
    required this.onMicrophoneTap,
    super.key,
  });
  // coverage:ignore-end

  /// Holds the search text.
  final TextEditingController controller;

  /// Holds the field's focus, and with it the keyboard.
  final FocusNode focusNode;

  /// The texts to show and announce.
  final SearchLabels labels;

  /// Decides the look of the microphone icon.
  final DictationStatus status;

  /// Called when the user edits the text.
  final ValueChanged<String> onChanged;

  /// Called when the user presses the keyboard's search key.
  final ValueChanged<String> onSubmitted;

  /// Called when the magnify icon is tapped.
  final VoidCallback onSearchIconTap;

  /// Called when the microphone icon is tapped while available.
  final VoidCallback onMicrophoneTap;

  /// The microphone's tap handler, `null` when it must be disabled.
  @protected
  VoidCallback? get microphoneAction =>
      status == DictationStatus.unavailable ? null : onMicrophoneTap;

  /// The microphone's label for assistive technology.
  @protected
  String get microphoneLabel =>
      status.isActive ? labels.stopDictation : labels.startDictation;
}
