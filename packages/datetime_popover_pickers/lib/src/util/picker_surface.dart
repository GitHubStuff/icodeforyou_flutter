// packages/datetime_popover_pickers/lib/src/util/picker_surface.dart
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datetime_popover_pickers/src/picker_size.dart';

/// Builds a picker from the label [style] that suits its surface.
typedef PickerSurfaceBuilder =
    Widget Function(BuildContext context, TextStyle style);

/// Gives a picker colours that stay readable on the surface behind it.
///
/// A [CupertinoTheme] does not always match that surface. A dark Material
/// `Theme` inside a light app keeps the light [CupertinoTheme] of the app,
/// and an app built on another Material library may supply none at all.
///
/// So the surrounding text colour decides: light text means a dark surface,
/// and dark text a light one. A [CupertinoTheme] decides instead when it is
/// closer to the picker than that text colour, or when the colour is neither
/// clearly light nor clearly dark. The system setting comes last.
class PickerSurface extends StatelessWidget {
  /// Creates a surface for the picker that [builder] builds.
  const new({
    required this.size,
    required this.builder,
    this.textStyle,
    super.key,
  });

  /// Size preset that sets the font size of the labels.
  final PickerSize size;

  /// Style overrides for the labels, apart from their font size.
  final TextStyle? textStyle;

  /// Builds the picker with its colours resolved for the surface.
  final PickerSurfaceBuilder builder;

  /// Text with a luminance below this is clearly dark.
  static const double _darkTextLimit = 0.2;

  /// Text with a luminance above this is clearly light.
  static const double _lightTextLimit = 0.5;

  static CupertinoThemeData _themeOf(BuildContext context) {
    final theme = context
        .dependOnInheritedWidgetOfExactType<InheritedCupertinoTheme>()
        ?.theme
        .data;
    if (theme == null) {
      return CupertinoThemeData(brightness: _surfaceBrightnessOf(context));
    }
    return _isThemeCloserThanText(context)
        ? theme
        : theme.copyWith(brightness: _surfaceBrightnessOf(context));
  }

  static bool _isThemeCloserThanText(BuildContext context) =>
      _depthOf<InheritedCupertinoTheme>(context) >
      _depthOf<DefaultTextStyle>(context);

  /// Depth in the tree of the nearest [T], or 0 when there is none.
  static int _depthOf<T extends InheritedWidget>(BuildContext context) =>
      context.getElementForInheritedWidgetOfExactType<T>()?.depth ?? 0;

  static Brightness? _surfaceBrightnessOf(BuildContext context) {
    final luminance = DefaultTextStyle.of(
      context,
    ).style.color?.computeLuminance();
    if (luminance == null) return null;
    if (luminance < _darkTextLimit) return Brightness.light;
    if (luminance > _lightTextLimit) return Brightness.dark;
    return null;
  }

  TextStyle _resolveStyle(BuildContext context) {
    final style = CupertinoTheme.of(context).textTheme.pickerTextStyle
        .merge(textStyle)
        .merge(size.textStyle);
    return style.copyWith(
      color: CupertinoDynamicColor.maybeResolve(style.color, context),
    );
  }

  // The theme is always inserted, even when it changes nothing. Adding or
  // removing it later would rebuild the wheels and lose their positions.
  @override
  Widget build(BuildContext context) => CupertinoTheme(
    data: _themeOf(context),
    child: Builder(
      builder: (context) => builder(context, _resolveStyle(context)),
    ),
  );
}
