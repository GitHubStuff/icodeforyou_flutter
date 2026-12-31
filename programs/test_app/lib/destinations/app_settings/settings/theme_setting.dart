// programs/test_app/lib/destinations/app_settings/settings/theme_setting.dart
import 'package:material_ui/material_ui.dart';
import 'package:test_app/destinations/app_settings/widgets/titled_setting.dart'
    show TitledSetting;
import 'package:theme_mode_widget/theme_mode_widget.dart' show ThemeModeWidget;

/// The setting that chooses the app's dark, light or system theme.
///
/// Requires a `BlocProvider<ThemeModeCubit>` and a [Material] above it.
final class ThemeSetting extends StatelessWidget {
  /// Creates the theme setting.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const TitledSetting(
      title: 'Application Theme',
      child: ThemeModeWidget(
        dark: Text('Dark'),
        light: Text('Light'),
        system: Text('System'),
      ),
    );
  }
}
