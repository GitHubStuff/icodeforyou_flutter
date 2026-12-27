// packages/place_holder_widget/lib/src/place_holder_screen.dart

import 'package:material_ui/material_ui.dart';
import 'package:place_holder_widget/src/place_holder_widget.dart'
    show PlaceholderWidget;

/// A full-screen scaffold that presents a [PlaceholderWidget].
///
/// Wraps an optional [header] and [body] inside a [Scaffold] to serve as a
/// temporary or default placeholder destination during application navigation.
///
/// See also:
///
///  * [PlaceholderWidget], the presentation widget rendering the content.
class PlaceholderScreen extends StatelessWidget {
  /// Creates a [PlaceholderScreen] with an optional [header] and [body].
  const PlaceholderScreen({super.key, this.header, this.body});

  /// Creates a [PlaceholderScreen] displaying [string] as a stylized header.
  factory PlaceholderScreen.withString(String string, {Widget? body}) {
    final textWidget = Text(
      string,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: Colors.deepPurpleAccent,
      ),
    );
    return PlaceholderScreen(
      header: textWidget,
      body: body,
    );
  }

  /// The route path used by routing packages such as `GoRouter`.
  static String get route => '/place_holder_screen';

  /// The widget displayed at the top section of the placeholder.
  final Widget? header;

  /// The primary content widget displayed beneath the [header].
  final Widget? body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PlaceholderWidget(
        header: header,
        body: body,
      ),
    );
  }
}
