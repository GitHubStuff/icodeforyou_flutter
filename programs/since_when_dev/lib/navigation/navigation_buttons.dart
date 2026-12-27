// programs/since_when_dev/lib/navigation/navigation_buttons.dart

// <repo-relative path — give it to me and I'll fill this in>
import 'package:app_navigation/app_navigation.dart'
    show NavButtonProperties, NavSlot;
import 'package:application_settings_widget/application_settings_widget.dart'
    show ApplicationSettingsWidget;
import 'package:demo/default_home_screen/default_welcome_screen.dart'
    show DefaultWelcomeScreen;
import 'package:haptic_intensity/haptic_intensity.dart' show HapticIntensity;
import 'package:material_ui/material_ui.dart';
import 'package:since_when_dev/example_menu_screen/shared_search_body.dart'
    show SharedSearchBody;

/// The destinations shown in the navigation dock.
enum NavigationButtons implements NavButtonProperties {
  /// The home destination.
  home(
    slot: .pinned,
    iconData: Icons.home_outlined,
    caption: 'Home',
    haptic: HapticIntensity.primary,
    viewBuilder: DefaultWelcomeScreen.new,
  ),

  /// The more button
  more(
    slot: .more,
    iconData: Icons.more_horiz,
    caption: 'More',
    haptic: HapticIntensity.primary,
    viewBuilder: DefaultWelcomeScreen.new, //TODO(steven): Find a method
  ),

  /// The settings destination.
  settings(
    slot: .overflow,
    iconData: Icons.settings_outlined,
    caption: 'Settings',
    haptic: HapticIntensity.primary,
    viewBuilder: ApplicationSettingsWidget.new,
  ),

  /// The search destination.
  search(
    slot: .pinned,
    iconData: Icons.search,
    caption: 'Search',
    haptic: HapticIntensity.primary,
    viewBuilder: SharedSearchBody.new,
  ),
  ;

  const NavigationButtons({
    required this.slot,
    required this.iconData,
    required this.caption,
    required this.haptic,
    required this.viewBuilder,
  });

  @override
  final NavSlot slot;

  @override
  final IconData iconData;

  @override
  final String caption;

  /// Haptics associated with a menu button.
  @override
  final HapticIntensity haptic;

  /// Builds this destination's view.
  ///
  /// A constant tear-off so the member stays const. Invoked once per
  /// destination inside `DockScreen`'s build; the returned widget is
  /// kept alive in the view stack for the screen's lifetime.
  @override
  final Widget Function() viewBuilder;

  /// List of buttons in the dock
  static const List<NavigationButtons> dockItems = [
    home,
    more,
    search,
    settings,
  ];

  /// List of buttons in the rail
  static const List<NavigationButtons> railItems = [
    home,
    search,
    more,
    settings,
  ];
}
