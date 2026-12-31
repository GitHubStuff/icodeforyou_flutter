// programs/{{name.snakeCase()}}/lib/home/home_screen.dart

import 'package:material_ui/material_ui.dart';

/// The first screen after start-up. Replace it with your own.
class HomeScreen extends StatelessWidget {
  /// Creates the home screen.
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('Hello World!')));
  }
}
