// packages/application_settings_widget/lib/src/util/settings_sliver.dart
import 'package:flutter/widgets.dart';
import 'package:gap/gap.dart';

/// Vertical space between two neighbouring settings.
const double settingsGap = 8;

/// The scrolling list of settings shared by every platform's settings widget.
///
/// Must be placed inside a [CustomScrollView]. Rows are built lazily, so a
/// setting that scrolls far off-screen may be disposed; keep its value in the
/// caller's state rather than in the row itself.
class SettingsSliver extends StatelessWidget {
  /// Lays out [settings] top to bottom, [settingsGap] apart.
  const SettingsSliver({required this.settings, super.key});

  /// The settings, in display order.
  final List<Widget> settings;

  @override
  Widget build(BuildContext context) {
    return SliverList.separated(
      itemCount: settings.length,
      itemBuilder: (_, index) => settings[index],
      separatorBuilder: (_, _) => const Gap(settingsGap),
    );
  }
}
