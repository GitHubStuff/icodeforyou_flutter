// packages/length_colored_border_field/lib/src/length_colored_border_field.dart

import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:length_colored_border_field/src/color_point_ramp.dart'
    show ColorPointRamp;
import 'package:material_ui/material_ui.dart';

/// A [TextField] whose border color is driven by current text length,
/// resolved through a [ColorPointRamp].
///
/// When [maxLength] is non-null, a counter pill renders on the top-right
/// edge of the border showing `current/max`, and input is hard-capped at
/// [maxLength] characters. When [maxLength] is null, no counter renders
/// and no cap applies.
///
/// Length is counted in user-perceived characters, as [TextField.maxLength]
/// does, so an emoji counts as one.
///
/// If [controller] is null, the widget creates and disposes its own
/// [TextEditingController]. If [controller] is supplied, the caller owns
/// its lifecycle. When a rebuild takes a supplied controller away, the text
/// carries over to a controller that the widget owns.
class LengthColoredBorderField extends StatefulWidget {
  /// Creates a [LengthColoredBorderField] driven by [ramp].
  ///
  /// [maxLength], when supplied, must be greater than zero.
  const LengthColoredBorderField({
    required this.ramp,
    this.controller,
    this.style,
    this.maxLength,
    super.key,
  }) : assert(
         maxLength == null || maxLength > 0,
         'maxLength must be greater than zero',
       );

  /// The ramp mapping text length to border color.
  final ColorPointRamp ramp;

  /// Optional caller-owned controller. When null, the widget owns one.
  final TextEditingController? controller;

  /// Optional text style forwarded to the inner [TextField].
  final TextStyle? style;

  /// Optional hard cap on input length. When non-null, a counter pill
  /// renders on the top-right of the border and input is limited to this
  /// many characters.
  final int? maxLength;

  @override
  State<LengthColoredBorderField> createState() =>
      _LengthColoredBorderFieldState();
}

/// The length-derived values the field renders from.
///
/// Value equality lets the state skip rebuilds when a controller
/// notification changes neither the length nor the resolved color.
class _LengthSnapshot extends Equatable {
  const _LengthSnapshot({
    required this.length,
    required this.borderColor,
  });

  final int length;
  final Color borderColor;

  @override
  List<Object?> get props => [length, borderColor];
}

class _LengthColoredBorderFieldState extends State<LengthColoredBorderField> {
  late TextEditingController _controller;
  late bool _ownsController;
  late _LengthSnapshot _snapshot;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? TextEditingController();
    _snapshot = _resolveSnapshot();
    _controller.addListener(_syncSnapshot);
  }

  @override
  void didUpdateWidget(LengthColoredBorderField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) _replaceController();
    // A build always follows didUpdateWidget, so no setState is needed.
    _snapshot = _resolveSnapshot();
  }

  @override
  void dispose() {
    _controller.removeListener(_syncSnapshot);
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _replaceController() {
    final previous = _controller;
    final ownedPrevious = _ownsController;

    previous.removeListener(_syncSnapshot);
    _ownsController = widget.controller == null;
    _controller =
        widget.controller ?? TextEditingController.fromValue(previous.value);
    _controller.addListener(_syncSnapshot);
    if (ownedPrevious) previous.dispose();
  }

  _LengthSnapshot _resolveSnapshot() {
    final length = _controller.text.characters.length;
    return _LengthSnapshot(
      length: length,
      borderColor: widget.ramp.colorFor(length),
    );
  }

  void _syncSnapshot() {
    final next = _resolveSnapshot();
    if (next == _snapshot) return;
    setState(() => _snapshot = next);
  }

  @override
  Widget build(BuildContext context) {
    final borderColor = _snapshot.borderColor;
    final maxLength = widget.maxLength;
    final enabled = OutlineInputBorder(
      borderSide: BorderSide(color: borderColor),
    );
    final focused = OutlineInputBorder(
      borderSide: BorderSide(color: borderColor, width: 2),
    );

    final field = TextField(
      controller: _controller,
      style: widget.style,
      maxLength: maxLength,
      // Hide the default below-field counter; we render our own on the border.
      buildCounter: _hiddenCounter,
      inputFormatters: maxLength == null
          ? null
          : [LengthLimitingTextInputFormatter(maxLength)],
      decoration: InputDecoration(
        border: enabled,
        enabledBorder: enabled,
        focusedBorder: focused,
      ),
    );

    // The Stack is there with or without a counter, so the field keeps its
    // state (focus, scroll offset) when maxLength is switched on or off.
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        field,
        if (maxLength != null)
          Positioned(
            top: -8,
            right: 12,
            child: _CounterPill(
              length: _snapshot.length,
              maxLength: maxLength,
              color: borderColor,
              background: Theme.of(context).scaffoldBackgroundColor,
            ),
          ),
      ],
    );
  }

  Widget? _hiddenCounter(
    BuildContext context, {
    required int currentLength,
    required int? maxLength,
    required bool isFocused,
  }) => null;
}

class _CounterPill extends StatelessWidget {
  const _CounterPill({
    required this.length,
    required this.maxLength,
    required this.color,
    required this.background,
  });

  final int length;
  final int maxLength;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$length/$maxLength',
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          height: 1,
        ),
      ),
    );
  }
}
