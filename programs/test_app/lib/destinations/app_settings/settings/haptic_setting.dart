// programs/test_app/lib/destinations/app_settings/settings/haptic_setting.dart
import 'package:haptic_widget/haptic_widget.dart'
    show HapticLabel, HapticWidget;
import 'package:material_ui/material_ui.dart';
import 'package:test_app/destinations/app_settings/widgets/titled_setting.dart'
    show TitledSetting;

/// The setting that chooses the app-wide haptic intensity.
///
/// Requires a `BlocProvider<HapticCubit>` and a [Material] above it.
final class HapticSetting extends StatelessWidget {
  /// Creates the haptic setting.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const TitledSetting(
      title: 'Application Haptic Intensity',
      child: HapticWidget(
        light: HapticLabel.light('Light'),
        medium: HapticLabel.medium('Medium'),
        heavy: HapticLabel.heavy('Heavy'),
        selection: HapticLabel.selection('Tick'),
        vibrate: HapticLabel.vibrate('Buzz'),
        success: HapticLabel.success('Success'),
        warning: HapticLabel.warning('Warning'),
        error: HapticLabel.error('Error'),
        none: HapticLabel.none('Off'),
      ),
    );
  }
}
