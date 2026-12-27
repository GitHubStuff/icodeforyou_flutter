// programs/widgetbook_workspace/lib/packages/app_navigation/demo_nav_items.dart
import 'package:app_navigation/app_navigation.dart'
    show NavButtonProperties, NavSlot;
import 'package:haptic_intensity/haptic_intensity.dart' show HapticIntensity;
import 'package:material_ui/material_ui.dart';

/// Demo destinations shared by every `app_navigation` use case.
///
/// Stands in for the enum an end-user app would define (e.g. `DockItems`).
/// [order] is the list a screen receives; [iconOnly] and [captionOnly]
/// sit outside it and exist only to show a button with partial content.
enum DemoNavItems implements NavButtonProperties {
  /// Pinned destination with an icon and a caption.
  home(NavSlot.pinned, Icons.home, 'Home', _homeView),

  /// Pinned destination with an icon and a caption.
  search(NavSlot.pinned, Icons.search, 'Search', _searchView),

  /// Pinned destination with an icon and a caption.
  settings(NavSlot.pinned, Icons.settings, 'Settings', _settingsView),

  /// The `more` affordance.
  more(NavSlot.more, Icons.more_horiz, 'More', _moreView),

  /// Overflow destination, reachable only through [more].
  library(NavSlot.overflow, Icons.video_library, 'Library', _libraryView),

  /// Overflow destination, reachable only through [more].
  profile(NavSlot.overflow, Icons.person, 'Profile', _profileView),

  /// Pinned destination with an icon and no caption.
  iconOnly(NavSlot.pinned, Icons.star, null, _iconOnlyView),

  /// Pinned destination with a caption and no icon.
  captionOnly(NavSlot.pinned, null, 'Caption', _captionOnlyView);

  const DemoNavItems(this.slot, this.iconData, this.caption, this.viewBuilder);

  /// Every destination a screen receives, in display order.
  static const List<DemoNavItems> order = [
    home,
    search,
    settings,
    more,
    library,
    profile,
  ];

  /// The destinations behind [more], in display order.
  static const List<DemoNavItems> overflow = [library, profile];

  /// Destination shown when nothing else is selected.
  static const DemoNavItems initial = home;

  /// Footprint shared by every button.
  static const Size size = Size(80, 64);

  @override
  final NavSlot slot;

  @override
  final IconData? iconData;

  @override
  final String? caption;

  @override
  final Widget Function() viewBuilder;

  @override
  HapticIntensity get haptic => HapticIntensity.primary;
}

Widget _homeView() => const _DemoView(DemoNavItems.home);

Widget _searchView() => const _DemoView(DemoNavItems.search);

Widget _settingsView() => const _DemoView(DemoNavItems.settings);

Widget _moreView() => const _DemoView(DemoNavItems.more);

Widget _libraryView() => const _DemoView(DemoNavItems.library);

Widget _profileView() => const _DemoView(DemoNavItems.profile);

Widget _iconOnlyView() => const _DemoView(DemoNavItems.iconOnly);

Widget _captionOnlyView() => const _DemoView(DemoNavItems.captionOnly);

/// Placeholder body for a destination: its icon above its caption.
class _DemoView extends StatelessWidget {
  const _DemoView(this.item);

  final DemoNavItems item;

  @override
  Widget build(BuildContext context) {
    final iconData = item.iconData;
    final caption = item.caption;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          if (iconData != null) Icon(iconData, size: 64),
          if (caption != null)
            Text(caption, style: Theme.of(context).textTheme.headlineMedium),
        ],
      ),
    );
  }
}
