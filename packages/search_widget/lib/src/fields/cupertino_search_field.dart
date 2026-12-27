// packages/search_widget/lib/src/fields/cupertino_search_field.dart
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:search_widget/src/dictation/dictation_status.dart' show DictationStatus;
import 'package:search_widget/src/fields/search_field.dart' show SearchField;

/// The Cupertino look.
final class CupertinoSearchField extends SearchField {
  // coverage:ignore-start
  /// Creates a Cupertino search field.
  const CupertinoSearchField({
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

  static const _decoration = BoxDecoration(
    color: CupertinoColors.tertiarySystemBackground,
    border: Border.fromBorderSide(
      BorderSide(color: CupertinoColors.separator),
    ),
    borderRadius: BorderRadius.all(Radius.circular(22)),
  );

  @override
  Widget build(BuildContext context) {
    return CupertinoTextField(
      controller: controller,
      focusNode: focusNode,
      placeholder: labels.hint,
      textInputAction: TextInputAction.search,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      decoration: _decoration,
      prefix: _FieldIcon(
        icon: CupertinoIcons.search,
        color: CupertinoColors.secondaryLabel,
        label: labels.searchIcon,
        onTap: onSearchIconTap,
      ),
      suffix: _FieldIcon(
        icon: _microphoneIcon,
        color: _microphoneColor,
        label: microphoneLabel,
        onTap: microphoneAction,
      ),
    );
  }

  IconData get _microphoneIcon => switch (status) {
    DictationStatus.idle || DictationStatus.starting => CupertinoIcons.mic,
    DictationStatus.listening => CupertinoIcons.mic_fill,
    DictationStatus.unavailable => CupertinoIcons.mic_slash,
  };

  Color get _microphoneColor => switch (status) {
    DictationStatus.idle ||
    DictationStatus.starting => CupertinoColors.secondaryLabel,
    DictationStatus.listening => CupertinoColors.systemRed,
    DictationStatus.unavailable => CupertinoColors.inactiveGray,
  };
}

/// An icon button with Apple's minimum touch target.
final class _FieldIcon extends StatelessWidget {
  const _FieldIcon({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  static const double _touchTarget = 44;

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: const Size.square(_touchTarget),
      onPressed: onTap,
      child: Icon(
        icon,
        color: CupertinoDynamicColor.resolve(color, context),
        semanticLabel: label,
      ),
    );
  }
}
