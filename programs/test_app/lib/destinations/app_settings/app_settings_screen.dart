// programs/test_app/lib/destinations/app_settings/app_settings_screen.dart

import 'package:application_settings_widget/application_settings_widget.dart'
    show ApplicationSettingsWidget;
import 'package:gap/gap.dart' show Gap;
import 'package:material_ui/material_ui.dart';
import 'package:theme_mode_widget/theme_mode_widget.dart' show ThemeModeWidget;

/// The app's settings screen: an [ApplicationSettingsWidget] filled with
/// this app's settings.
///
/// [ApplicationSettingsWidget] handles the platform-specific layout, while
/// this class decides which settings appear and in what order. To add a
/// setting, append its widget to the `settings` list in [build].
///
/// Rows are built lazily and may be disposed when scrolled off-screen, so
/// keep a setting's value in a cubit or other external state, not in the
/// row's own [State].
///
/// Requires a `BlocProvider<ThemeModeCubit>` above it, for
/// [ThemeModeWidget]. Supplies the [Material] ancestor that the radio rows
/// need, made transparent so the background behind it shows through.
final class AppSettingsScreen extends StatelessWidget {
  /// Creates the settings screen.
  ///
  /// Takes no parameters besides [key], so that the constructor tear-off
  /// `AppSettingsScreen.new` can be used where a widget builder without
  /// app-specific arguments is expected.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.titleLarge
        ?.copyWith(fontWeight: FontWeight.bold);

    return Material(
      type: MaterialType.transparency,
      child: ApplicationSettingsWidget(
        settings: [
          const Gap(12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Application Theme', style: titleStyle),
              const Gap(4),
              const ThemeModeWidget(
                dark: Text('Dark'),
                light: Text('Light'),
                system: Text('System'),
              ),
            ],
          ),

          // Add the next setting here.
        ],
      ),
    );
  }
}
