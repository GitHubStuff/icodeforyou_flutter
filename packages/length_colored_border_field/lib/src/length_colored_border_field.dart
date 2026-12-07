// packages/length_colored_border_field/lib/src/length_colored_border_field.dart

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:length_colored_border_field/src/color_point_ramp.dart'
    show ColorPointRamp;

/// A [TextField] whose border color is driven by current text length,
/// resolved through a [ColorPointRamp].
///
/// When [maxLength] is non-null, a counter pill renders on the top-right
/// edge of the border showing `current/max`, and input is hard-capped at
/// [maxLength] characters. When [maxLength] is null, no counter renders
/// and no cap applies.
///
/// If [controller] is null, the widget creates and disposes its own
/// [TextEditingController]. If [controller] is supplied, the caller owns
/// its lifecycle.
class LengthColoredBorderField extends StatefulWidget {
  /// Creates a [LengthColoredBorderField] driven by [ramp].
  const LengthColoredBorderField({
    required this.ramp,
    this.controller,
    this.style,
    this.maxLength,
    super.key,
  });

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
  late final TextEditingController _controller;
  late final bool _ownsController;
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
    if (widget.ramp != oldWidget.ramp) _syncSnapshot();
  }

  @override
  void dispose() {
    _controller.removeListener(_syncSnapshot);
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  _LengthSnapshot _resolveSnapshot() {
    final length = _controller.text.length;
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
    final enabled = OutlineInputBorder(
      borderSide: BorderSide(color: borderColor),
    );
    final focused = OutlineInputBorder(
      borderSide: BorderSide(color: borderColor, width: 2),
    );

    final field = TextField(
      controller: _controller,
      style: widget.style,
      maxLength: widget.maxLength,
      // Hide the default below-field counter; we render our own on the border.
      buildCounter: _hiddenCounter,
      inputFormatters: widget.maxLength == null
          ? null
          : [LengthLimitingTextInputFormatter(widget.maxLength)],
      decoration: InputDecoration(
        border: enabled,
        enabledBorder: enabled,
        focusedBorder: focused,
      ),
    );

    if (widget.maxLength == null) return field;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        field,
        Positioned(
          top: -8,
          right: 12,
          child: _CounterPill(
            length: _snapshot.length,
            maxLength: widget.maxLength!,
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
