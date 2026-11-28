// programs/since_when_dev/lib/navigation/navigation_chooser.dart

import 'package:app_navigation/app_navigation.dart' show DockScreen, RailScreen;
import 'package:flutter/widgets.dart';
import 'package:platform_utils/platform_utils.dart' show OrientationFactor;
import 'package:since_when_dev/navigation/dock_button_sizes.dart'
    show DockButtonSize;
import 'package:since_when_dev/navigation/navigation_buttons.dart'
    show NavigationButtons;
import 'package:since_when_dev/navigation/rail_button_sizes.dart'
    show RailButtonSize;

/// Picks the navigation shell for the current orientation.
///
/// Portrait shows a [DockScreen] along the bottom edge; landscape shows
/// a [RailScreen] along the left edge. Orientation comes from
/// [OrientationFactor.of], which reads window geometry, so the same
/// rule covers device rotation and desktop/web window resizing.
///
/// Stateless on purpose. The two screens are different widget types, so
/// when the orientation flips Flutter discards one subtree and builds
/// the other from scratch; selection survives because it lives in the
/// `NavigationCubit` provided above this widget.
class NavigationChooser extends StatelessWidget {
  /// Creates the chooser.
  const NavigationChooser({super.key});

  /// Used by GoRoute for navigation
  static const route = '/navigation_chooser';

  @override
  Widget build(BuildContext context) {
    return switch (OrientationFactor.of(context)) {
      Orientation.portrait => const DockScreen<NavigationButtons>(
        buttons: NavigationButtons.dockItems,
        initial: .home,
        more: .more,
        size: DockButtonSize.defaultSize,
      ),
      Orientation.landscape => const RailScreen<NavigationButtons>(
        buttons: NavigationButtons.railItems,
        initial: .home,
        more: .more,
        size: RailButtonSize.defaultSize,
      ),
    };
  }
}
