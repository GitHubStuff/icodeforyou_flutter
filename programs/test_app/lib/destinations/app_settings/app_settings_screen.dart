// programs/test_app/lib/destinations/app_settings/app_settings_screen.dart
import 'package:application_settings_widget/application_settings_widget.dart'
    show ApplicationSettingsWidget;
import 'package:gap/gap.dart' show Gap;
import 'package:material_ui/material_ui.dart';
import 'package:test_app/destinations/app_settings/settings/haptic_setting.dart'
    show HapticSetting;
import 'package:test_app/destinations/app_settings/settings/theme_setting.dart'
    show ThemeSetting;

/// The app's settings screen: an [ApplicationSettingsWidget] filled with
/// this app's settings.
///
/// [ApplicationSettingsWidget] handles the platform-specific layout, while
/// this class decides which settings appear and in what order. To add a
/// setting, create its widget in the `settings` folder and append it to
/// the `settings` list in [build].
///
/// Rows are built lazily and may be disposed when scrolled off-screen, so
/// keep a setting's value in a cubit or other external state, not in the
/// row's own [State].
///
/// Requires a `BlocProvider<ThemeModeCubit>` above it for [ThemeSetting],
/// and a `BlocProvider<HapticCubit>` for [HapticSetting]. Supplies the
/// [Material] ancestor that the radio rows need, made transparent so the
/// background behind it shows through.
final class AppSettingsScreen extends StatelessWidget {
  /// Creates the settings screen.
  ///
  /// Takes no parameters besides [key], so that the constructor tear-off
  /// `AppSettingsScreen.new` can be used where a widget builder without
  /// app-specific arguments is expected.
  const new({super.key});

  static const double _gapSize = 10;

  @override
  Widget build(BuildContext context) {
    return const Material(
      type: MaterialType.transparency,
      child: ApplicationSettingsWidget(
        settings: [
          Gap(_gapSize),
          ThemeSetting(),
          Gap(_gapSize),
          HapticSetting(),
          // Add the next setting here.
        ],
      ),
    );
  }
}
