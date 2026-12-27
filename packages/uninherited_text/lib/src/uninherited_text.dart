// packages/uninherited_text/lib/src/uninherited_text.dart

import 'package:material_ui/material_ui.dart';

/// {@template uninherited_text}
/// A centered message that renders correctly with no inherited widgets
/// above it.
///
/// A plain [Text] depends on ancestors that an app normally supplies: a
/// [Directionality] to lay out its glyphs and a [DefaultTextStyle] to
/// style them. Mounted above [MaterialApp] — for example on a splash or
/// failure surface shown before the app's widget tree exists — neither
/// is present, so [Text] throws for lack of a [Directionality] or falls
/// back to the framework's unstyled error look.
///
/// [UninheritedText] supplies those ancestors itself, so it can be used
/// as the root widget:
///
/// * a [Directionality], fixed to [TextDirection.ltr];
/// * a [ColoredBox] painting [backgroundColor] behind the message;
/// * a [Center] placing the message in the middle of the available
///   space;
/// * a [DefaultTextStyle] applying [style].
///
/// ```dart
/// runApp(const UninheritedText('Startup failed'));
/// ```
///
/// See also:
///
///  * [Text], which this widget wraps and which needs the ancestors
///    listed above.
///  * [DefaultTextStyle], the mechanism used to apply [style].
/// {@endtemplate}
class UninheritedText extends StatelessWidget {
  /// {@macro uninherited_text}
  ///
  /// [text] is the message to display.
  ///
  /// [backgroundColor] defaults to [Colors.black]. [style] defaults to
  /// bold, 32-point [Colors.redAccent] text with no decoration.
  const UninheritedText(
    this.text, {
    super.key,
    this.backgroundColor = Colors.black,
    this.style = const TextStyle(
      color: Colors.redAccent,
      fontSize: 32,
      decoration: TextDecoration.none,
      fontWeight: FontWeight.w700,
    ),
  });

  /// The message shown at the center of the widget.
  final String text;

  /// The color painted behind [text], filling the widget's bounds.
  ///
  /// Defaults to [Colors.black].
  final Color backgroundColor;

  /// The style applied to [text] through a [DefaultTextStyle].
  ///
  /// Replaces the default wholesale rather than merging with it. A
  /// custom style should keep `decoration: TextDecoration.none`: with no
  /// [Material] ancestor, text that leaves the decoration unset is drawn
  /// with the framework's yellow double underline.
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: backgroundColor,
        child: Center(
          child: DefaultTextStyle(
            style: style,
            child: Text(text),
          ),
        ),
      ),
    );
  }
}
