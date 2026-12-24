// packages/search_widget/lib/src/search_widget.dart
import 'dart:async' show unawaited;

import 'package:flutter/services.dart' show SystemChannels;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart' show BlocBuilder;
import 'package:platform_tools/platform_tools.dart' show OSPlatform;
import 'package:search_widget/src/dictation/dictation_cubit.dart'
    show DictationCubit;
import 'package:search_widget/src/dictation/dictation_status.dart'
    show DictationStatus;
import 'package:search_widget/src/fields/cupertino_search_field.dart'
    show CupertinoSearchField;
import 'package:search_widget/src/fields/material_search_field.dart'
    show MaterialSearchField;
import 'package:search_widget/src/search_labels.dart' show SearchLabels;
import 'package:speech_input/speech_input.dart'
    show SpeechInputAbstract, SpeechInputError;

/// A rounded search field that can be typed or dictated into.
///
/// Fills its parent's width, less 8 points on each side.
///
/// Looks Material on Android and Linux, where it needs a `Material` ancestor.
/// Looks Cupertino on iOS, macOS, web and Windows. Fuchsia throws an
/// [UnimplementedError].
///
/// * The magnify icon clears the text, ends dictation and closes the
///   keyboard. On an empty, inactive field it opens the keyboard instead.
/// * The microphone icon opens the keyboard and starts dictation, which
///   appends to the text. Tapping it again, or typing, ends dictation and
///   keeps the text.
class SearchWidget extends StatefulWidget {
  /// Creates a search field that dictates through [speechInput].
  const SearchWidget({
    required this.speechInput,
    this.onChanged,
    this.onSubmitted,
    this.onSpeechError,
    this.labels = const SearchLabels(),
    super.key,
  });

  /// Supplies dictation. Read once, when the widget is first built.
  final SpeechInputAbstract speechInput;

  /// Called whenever the text changes: typed, dictated or cleared.
  final ValueChanged<String>? onChanged;

  /// Called when the user presses the keyboard's search key.
  final ValueChanged<String>? onSubmitted;

  /// Called when dictation fails or is not permitted.
  final ValueChanged<SpeechInputError>? onSpeechError;

  /// The texts to show and announce.
  final SearchLabels labels;

  @override
  State<SearchWidget> createState() => _SearchWidgetState();
}

class _SearchWidgetState extends State<SearchWidget> {
  static const _insets = EdgeInsets.symmetric(horizontal: 8);

  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  late final DictationCubit _dictation;

  @override
  void initState() {
    super.initState();
    _dictation = DictationCubit(
      speechInput: widget.speechInput,
      onText: _onDictated,
      onError: (error) => widget.onSpeechError?.call(error),
    );
  }

  @override
  void dispose() {
    unawaited(_dictation.close());
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final buildField = switch (OSPlatform.current) {
      OSPlatform.android || OSPlatform.linux => MaterialSearchField.new,
      OSPlatform.iOS ||
      OSPlatform.macOS ||
      OSPlatform.web ||
      OSPlatform.windows => CupertinoSearchField.new,
      OSPlatform.fuchsia => throw UnimplementedError(),
    };
    return Padding(
      padding: _insets,
      child: BlocBuilder<DictationCubit, DictationStatus>(
        bloc: _dictation,
        builder: (context, status) => buildField(
          controller: _controller,
          focusNode: _focusNode,
          labels: widget.labels,
          status: status,
          onChanged: _onTyped,
          onSubmitted: _onSubmitted,
          onSearchIconTap: _onSearchIconTap,
          onMicrophoneTap: _onMicrophoneTap,
        ),
      ),
    );
  }

  bool get _isEmptyAndInactive =>
      _controller.text.isEmpty &&
      !_focusNode.hasFocus &&
      !_dictation.state.isActive;

  void _onTyped(String text) {
    unawaited(_dictation.cancel());
    widget.onChanged?.call(text);
  }

  void _onDictated(String text) {
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    widget.onChanged?.call(text);
  }

  void _onSubmitted(String text) {
    unawaited(_dictation.cancel());
    widget.onSubmitted?.call(text);
  }

  void _onSearchIconTap() => _isEmptyAndInactive ? _openKeyboard() : _reset();

  void _onMicrophoneTap() {
    if (!_dictation.state.isActive) _openKeyboard();
    unawaited(_dictation.toggle(existingText: _controller.text));
  }

  void _reset() {
    unawaited(_dictation.cancel());
    _focusNode.unfocus();
    if (_controller.text.isEmpty) return;
    _controller.clear();
    widget.onChanged?.call('');
  }

  void _openKeyboard() {
    if (!_focusNode.hasFocus) {
      _focusNode.requestFocus();
      return;
    }
    // Android's back button hides the keyboard but leaves the focus, so
    // requesting focus again would not bring the keyboard back.
    unawaited(SystemChannels.textInput.invokeMethod<void>('TextInput.show'));
  }
}
