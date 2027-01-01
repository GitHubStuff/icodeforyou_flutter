// programs/test_app/lib/startup/default_splash_art.dart

import 'package:material_ui/material_ui.dart';
import 'package:spinning_widget/spinning_widget.dart' show SpinningWidget;
import 'package:test_app/gen/assets.gen.dart' show Assets;

final Widget _splashArt = Assets.iconer.image(width: 240, height: 240);
const Duration _spinDuration = Duration(milliseconds: 2500);
const double _rotations = 4;

/// The first screen the user sees. Replace the logo with your own.
class DefaultSplashArt extends StatelessWidget {
  /// Creates the splash screen.
  const DefaultSplashArt({super.key});

  /// Navigation rouute
  static String get route => '/default_splash_art';

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: spinWidget()));
  }

  ///
  Widget spinWidget() => SpinningWidget(
    duration: _spinDuration,
    spinCount: _rotations,
    onCompleted: () => debugPrint('Done spinning'),
    child: _splashArt,
  );
}
