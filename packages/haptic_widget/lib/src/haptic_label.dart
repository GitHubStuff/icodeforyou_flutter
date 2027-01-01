// packages/haptic_widget/lib/src/haptic_label.dart
import 'package:material_ui/material_ui.dart'
    show
        BuildContext,
        Center,
        Expanded,
        Icon,
        IconData,
        Icons,
        Row,
        SizedBox,
        StatelessWidget,
        Text,
        Widget;

/// Side of the square each icon is centered in, so that every text
/// starts at the same offset whatever the size of its icon.
const double _iconExtent = 24;

const double _iconGap = 12;

/// An icon and text label for one row of a `HapticWidget`.
///
/// There is one constructor per intensity that `HapticWidget` offers,
/// and each fixes the icon for it. Light, medium and heavy share a dot
/// that grows with the strength of the haptic.
///
/// Needs a bounded width, which a `HapticWidget` row supplies.
final class HapticLabel extends StatelessWidget {
  /// Labels the light haptic with a small dot and [text].
  const new light(this.text, {super.key}) : _icon = Icons.circle, _iconSize = 8;

  /// Labels the medium haptic with a mid-sized dot and [text].
  const new medium(this.text, {super.key})
    : _icon = Icons.circle,
      _iconSize = 14;

  /// Labels the heavy haptic with a large dot and [text].
  const new heavy(this.text, {super.key})
    : _icon = Icons.circle,
      _iconSize = 22;

  /// Labels the selection haptic with a touching finger and [text].
  const new selection(this.text, {super.key})
    : _icon = Icons.touch_app,
      _iconSize = _iconExtent;

  /// Labels the vibrate haptic with a vibrating phone and [text].
  const new vibrate(this.text, {super.key})
    : _icon = Icons.vibration,
      _iconSize = _iconExtent;

  /// Labels the success haptic with a check mark and [text].
  const new success(this.text, {super.key})
    : _icon = Icons.check_circle_outline,
      _iconSize = _iconExtent;

  /// Labels the warning haptic with a warning triangle and [text].
  const new warning(this.text, {super.key})
    : _icon = Icons.warning_amber,
      _iconSize = _iconExtent;

  /// Labels the error haptic with an exclamation mark and [text].
  const new error(this.text, {super.key})
    : _icon = Icons.error_outline,
      _iconSize = _iconExtent;

  /// Labels the absence of a haptic with a blocked sign and [text].
  const new none(this.text, {super.key})
    : _icon = Icons.block,
      _iconSize = _iconExtent;

  /// The text shown after the icon.
  final String text;

  final IconData _icon;

  final double _iconSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: _iconGap,
      children: [
        SizedBox.square(
          dimension: _iconExtent,
          child: Center(child: Icon(_icon, size: _iconSize)),
        ),
        Expanded(child: Text(text)),
      ],
    );
  }
}
