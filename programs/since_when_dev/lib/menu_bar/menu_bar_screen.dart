// programs/since_when_dev/lib/menu_bar/menu_bar_screen.dart

import 'package:flutter/widgets.dart';
import 'package:place_holder_widget/place_holder_widget.dart'
    show PlaceholderScreen;

/// A screen widget that displays the menu bar interface.
///
/// Currently serves as a placeholder until the rail/dock navigation menus
/// are implemented.
class MenuBarScreen extends StatelessWidget {
  /// Constructor
  const MenuBarScreen({super.key});

  /// The route path used by `GoRoute` for navigating to this screen.
  static const route = '/menu_bar_screen';

  @override
  Widget build(BuildContext context) {
    // TODO(steven): Replace with the rail/dock menus
    return PlaceholderScreen.withString('Menu Bar Screen');
  }
}
