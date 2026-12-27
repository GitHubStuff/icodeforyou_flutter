// packages/ice_chip/lib/ice_chip.dart
import 'package:ext_color/ext_color.dart' show ColorExt;
import 'package:material_ui/material_ui.dart';

/// A stadium-shaped, tappable chip built on [FilterChip].
///
/// [IceChip] is a stateless presentation widget: it never tracks selection
/// state itself. Every tap simply fires [onPress], and the underlying
/// [FilterChip] is pinned to `selected: false` with the checkmark hidden, so
/// the chip always renders in a single, predictable visual state.
///
/// The chip's border color is theme-aware and resolved at build time:
/// white in dark mode, black in light mode. Because resolution happens in
/// [build], the chip reacts correctly to live theme changes without any
/// caller involvement.
///
/// The label color does not depend on the theme. It is black or white,
/// whichever contrasts with [backgroundColor], so the label stays readable on
/// the fill in light and dark mode. Text and icons that set their own color
/// keep it.
///
/// Two construction modes are available:
///
///  * [IceChip.new] — supply any [Widget] as the chip's label content.
///  * [IceChip.text] — supply a plain [String]; the chip builds an
///    upper-cased [Text] from it.
///
/// Example:
///
/// ```dart
/// // Arbitrary widget content.
/// IceChip(
///   const Icon(Icons.ac_unit),
///   backgroundColor: Colors.lightBlue.shade100,
///   showBorder: true,
///   onPress: () => debugPrint('brrr'),
/// );
///
/// // String content, upper-cased.
/// IceChip.text(
///   'Vanilla',
///   backgroundColor: Colors.lightBlue.shade100,
///   showBorder: false,
///   onPress: () => debugPrint('tapped'),
/// );
/// ```
class IceChip extends StatelessWidget {
  /// Creates an [IceChip] whose label content is an arbitrary [Widget].
  ///
  /// The positional [child] is declared as `Widget this.child`, which
  /// tightens the nullable field [IceChip.child] to non-nullable for this
  /// constructor: callers cannot pass `null`, and the analyzer enforces it
  /// at compile time.
  ///
  /// The private label field is initialized to `null`, establishing the
  /// class invariant that exactly one of [child] / `_label` is non-null.
  const IceChip(
    Widget this.child, {
    required this.backgroundColor,
    required this.showBorder,
    required this.onPress,
    super.key,
  }) : _label = null;

  /// Creates an [IceChip] from a plain [String] label.
  ///
  /// [build] upper-cases the [label] via [String.toUpperCase] and wraps it in
  /// a [Text]. The [label] must not be empty.
  ///
  /// [child] is initialized to `null`, upholding the invariant that exactly
  /// one of [child] / `_label` is non-null.
  IceChip.text(
    String label, {
    required this.backgroundColor,
    required this.showBorder,
    required this.onPress,
    super.key,
  }) : _label = label,
       child = null,
       assert(label.isNotEmpty, 'Empty string not allowed');

  /// The widget rendered as the chip's label content.
  ///
  /// Non-null when constructed via [IceChip.new]; `null` when constructed
  /// via [IceChip.text], in which case an upper-cased [Text] built from
  /// `_label` is used instead.
  ///
  /// Text and icons in it inherit a color that contrasts with
  /// [backgroundColor], unless they set their own.
  final Widget? child;

  /// The raw string label supplied to [IceChip.text].
  ///
  /// `null` when constructed via [IceChip.new]. When non-null, [build]
  /// upper-cases it and wraps it in a [Text].
  final String? _label;

  /// The fill color of the chip.
  ///
  /// Applied to both [FilterChip.backgroundColor] and
  /// [FilterChip.selectedColor] so the fill is identical regardless of the
  /// underlying chip's internal selected/unselected rendering paths. It
  /// takes precedence over an ambient [ChipThemeData.color].
  final Color backgroundColor;

  /// Whether the chip draws its theme-aware border.
  ///
  /// When `true`, a 3-logical-pixel border is drawn in white (dark mode) or
  /// black (light mode). When `false`, the border side is painted
  /// [Colors.transparent] — keeping the border *slot* occupied so the chip's
  /// overall size does not shift when toggling visibility.
  final bool showBorder;

  /// Called whenever the chip is tapped.
  ///
  /// The [FilterChip.onSelected] boolean is intentionally discarded: this
  /// widget is stateless and selection-free, so the callback is a plain
  /// [VoidCallback] rather than a `ValueChanged<bool>`.
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) {
    final labelColor = backgroundColor.contrastingColor();

    return FilterChip(
      // Prefer the caller-supplied widget; otherwise synthesize a Text from
      // the stored label. The `_label!` is safe by construction: the two
      // constructors guarantee exactly one of child / _label is non-null.
      label: IconTheme.merge(
        data: IconThemeData(color: labelColor),
        child: child ?? Text(_label!.toUpperCase()),
      ),
      labelStyle: TextStyle(color: labelColor),
      // Adapt FilterChip's ValueChanged<bool> contract to a VoidCallback —
      // the selection value is meaningless for this stateless chip.
      onSelected: (_) => onPress(),
      color: _fillOverride(context),
      backgroundColor: backgroundColor,
      // Mirror the background into selectedColor as a belt-and-suspenders
      // guard: even though `selected` is hard-pinned to false, the fill can
      // never diverge if that ever changes.
      selectedColor: backgroundColor,
      // This chip never represents selection state; it is a tap target only.
      selected: false,
      showCheckmark: false,
      // Stadium (pill) silhouette — fully rounded ends at any width.
      shape: const StadiumBorder(),
      side: BorderSide(
        // Transparent (rather than BorderSide.none) preserves the border's
        // layout contribution, so toggling showBorder never resizes the chip.
        color: showBorder ? _borderColor(context) : Colors.transparent,
        width: 3,
      ),
    );
  }

  /// The fill to force on the chip, or `null` when nothing competes with it.
  ///
  /// A [ChipThemeData.color] in the ambient theme outranks
  /// [FilterChip.backgroundColor], so [backgroundColor] has to be passed as
  /// [FilterChip.color] to win. That is done only when needed, because a
  /// non-null [FilterChip.color] switches off the chip's hover highlight.
  WidgetStateProperty<Color?>? _fillOverride(BuildContext context) =>
      ChipTheme.of(context).color == null
      ? null
      : WidgetStatePropertyAll<Color?>(backgroundColor);

  /// Resolves the theme-aware border color.
  ///
  /// Returns [Colors.white] when the ambient [Theme] brightness is
  /// [Brightness.dark], and [Colors.black] otherwise. Called from [build]
  /// so the color always reflects the *current* theme, including live
  /// light/dark switches.
  Color _borderColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? Colors.white : Colors.black;
  }
}
