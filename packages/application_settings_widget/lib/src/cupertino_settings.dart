// packages/application_settings_widget/lib/src/cupertino_settings.dart
import 'package:application_settings_widget/src/util/bottom_overlay_layout.dart'
    show BottomOverlayLayout;
import 'package:application_settings_widget/src/util/settings_sliver.dart'
    show SettingsSliver, settingsGap;
import 'package:flutter/widgets.dart';

/// A settings screen body modelled on Apple's Settings app.
///
/// [captionWidget] starts at the top-left and scrolls away with [settings].
/// [searchWidget] floats over the bottom edge, and rises above the keyboard,
/// while [settings] scroll behind it.
///
/// This widget only positions its children. The caller supplies the page
/// around it, the look of each child, and any filtering of [settings].
class CupertinoSettings extends StatelessWidget {
  /// Lays out [captionWidget], [settings] and the floating [searchWidget].
  const CupertinoSettings({
    required this.searchWidget,
    required this.captionWidget,
    required this.settings,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    super.key,
  });

  /// Navigation table name
  static const route = '/cupertino_settings';

  /// Floats along the bottom of the screen.
  final Widget searchWidget;

  /// Sits at the top-left, above the first setting.
  final Widget captionWidget;

  /// The settings, in display order.
  final List<Widget> settings;

  /// Space kept around the scrolling content and around [searchWidget], in
  /// addition to the screen's safe area.
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return BottomOverlayLayout(
      overlay: _FloatingSearch(padding: padding, child: searchWidget),
      bodyBuilder: _buildScrollView,
    );
  }

  Widget _buildScrollView(BuildContext context, double overlayHeight) {
    return CustomScrollView(
      slivers: [
        SliverSafeArea(
          bottom: false,
          sliver: SliverPadding(
            padding: padding.copyWith(bottom: overlayHeight),
            sliver: SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(child: _Caption(child: captionWidget)),
                SettingsSliver(settings: settings),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Holds the caption at the leading edge, one gap above the first setting.
class _Caption extends StatelessWidget {
  const _Caption({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: settingsGap),
      child: Align(alignment: AlignmentDirectional.topStart, child: child),
    );
  }
}

/// Keeps the search clear of the keyboard and the home indicator.
class _FloatingSearch extends StatelessWidget {
  const _FloatingSearch({required this.padding, required this.child});

  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
