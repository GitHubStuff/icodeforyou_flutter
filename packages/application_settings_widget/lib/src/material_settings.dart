// packages/application_settings_widget/lib/src/material_settings.dart
import 'package:application_settings_widget/src/util/settings_sliver.dart';
import 'package:flutter/widgets.dart';

/// A settings screen body modelled on Android's Settings app.
///
/// [searchWidget] floats along the top edge while [settings] scroll behind it.
///
/// This widget only positions its children. The caller supplies the page
/// around it, the look of each child, and any filtering of [settings].
class MaterialSettings extends StatelessWidget {
  /// Lays out the floating [searchWidget] and the [settings] below it.
  const MaterialSettings({
    required this.searchWidget,
    required this.settings,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    super.key,
  });

  /// Floats along the top of the screen.
  final Widget searchWidget;

  /// The settings, in display order.
  final List<Widget> settings;

  /// Space kept around [searchWidget] and around the scrolling content, in
  /// addition to the screen's safe area.
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;

    return CustomScrollView(
      slivers: [
        PinnedHeaderSliver(
          child: SafeArea(
            bottom: false,
            child: Padding(padding: padding, child: searchWidget),
          ),
        ),
        SliverSafeArea(
          top: false,
          sliver: SliverPadding(
            padding: padding.copyWith(
              top: 0,
              bottom: padding.bottom + keyboardHeight,
            ),
            sliver: SettingsSliver(settings: settings),
          ),
        ),
      ],
    );
  }
}
