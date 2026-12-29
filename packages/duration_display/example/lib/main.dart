// packages/duration_display/example/lib/main.dart

import 'package:duration_display_example/src/example_page.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const ExampleApp());

/// Shows every look of the package, with controls for its flags.
class ExampleApp extends StatelessWidget {
  /// Creates the app.
  const new({super.key});

  static const Color _seed = Color(0xFF1F4FD8);

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'duration_display',
    theme: ThemeData(colorSchemeSeed: _seed),
    darkTheme: ThemeData(colorSchemeSeed: _seed, brightness: Brightness.dark),
    home: const ExamplePage(),
  );
}
