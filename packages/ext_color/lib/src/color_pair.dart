// packages/ext_color/lib/src/color_pair.dart
import 'package:material_ui/material_ui.dart';

/// Manages a color as a pair: one source of truth for its dark and light forms.
class ColorPair {
  /// Creates a color pair of two colors
  const ColorPair({required this.dark, required this.light});

  /// Color used when the theme is [Brightness.dark].
  final Color dark;

  /// Color used when the theme is [Brightness.light].
  final Color light;

  /// Returns [dark] or [light] to match the brightness of the current theme.
  Color current(BuildContext context) => isDark(context) ? dark : light;

  /// Whether the current theme is [Brightness.dark].
  bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  /// Whether the current theme is [Brightness.light].
  bool isLight(BuildContext context) => !isDark(context);
}
