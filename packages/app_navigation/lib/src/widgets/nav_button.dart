// packages/app_navigation/lib/src/widgets/nav_button.dart

import 'dart:async' show unawaited;

import 'package:app_navigation/app_navigation.dart' show NavButtonProperties;
import 'package:haptic_intensity/haptic_intensity.dart' show HapticIntensity;
import 'package:material_ui/material_ui.dart';

/// {@template nav_button}
/// A tappable rendering of a single [NavButtonProperties] destination:
/// the item's [NavButtonProperties.iconData] above its
/// [NavButtonProperties.caption], inside an [InkWell] sized to [size].
///
/// When [selected], the whole [size] box is filled with the theme's
/// primary colour, the icon and caption take the matching "on" colour,
/// and the caption is bold. Otherwise the box is transparent and the
/// content uses the surface-variant colour.
///
/// Pure presentation. The button does not know which destination is
/// selected (the parent passes [selected]) and never calls
/// [NavButtonProperties.viewBuilder]; updating the screen body belongs
/// to whichever widget owns selection. On tap it fires the item's
/// [NavButtonProperties.haptic] and then reports the item through
/// [onTap].
///
/// The platform's tap sound, which Android plays by default, follows the
/// haptic: when the haptic resolves to [HapticIntensity.none], the tap is
/// silent too.
///
/// A null [onTap] disables the button: no ink, no haptic, no callback.
/// {@endtemplate}
class NavButton<T extends NavButtonProperties> extends StatelessWidget {
  /// {@macro nav_button}
  const new({
    required this.item,
    required this.size,
    required this.onTap,
    this.selected = false,
    super.key,
  });

  /// The destination this button represents.
  final T item;

  /// Fixed footprint of the button. Every button on a surface shares
  /// one size; the caller supplies it (e.g. `DockItems.size`).
  final Size size;

  /// Invoked with [item] after the haptic fires. `null` disables the
  /// button.
  final ValueChanged<T>? onTap;

  /// Whether this destination is the one currently shown.
  final bool selected;

  bool get _enabled => onTap != null;

  void _handleTap(BuildContext context) {
    if (item.haptic.resolve() != HapticIntensity.none) {
      unawaited(Feedback.forTap(context));
    }
    item.haptic.trigger();
    onTap!(item);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = selected ? scheme.onPrimary : scheme.onSurfaceVariant;
    final background = selected ? scheme.primary : Colors.transparent;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(size.shortestSide / 4),
    );
    final iconData = item.iconData;
    final caption = item.caption;

    return Semantics(
      button: true,
      selected: selected,
      enabled: _enabled,
      label: caption,
      child: SizedBox.fromSize(
        size: size,
        child: Material(
          color: background,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _enabled ? () => _handleTap(context) : null,
            // _handleTap plays the tap sound, when the haptic allows it.
            enableFeedback: false,
            customBorder: shape,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (iconData != null) Icon(iconData, color: foreground),
                if (caption != null)
                  Text(
                    caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: foreground,
                      fontWeight: selected ? FontWeight.w600 : null,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
