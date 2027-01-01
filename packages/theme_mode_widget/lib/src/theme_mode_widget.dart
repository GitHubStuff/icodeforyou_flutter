// packages/theme_mode_widget/lib/src/theme_mode_widget.dart
import 'dart:async' show unawaited;

import 'package:flutter_bloc/flutter_bloc.dart' show BlocBuilder, ReadContext;
import 'package:haptic_intensity/haptic_intensity.dart' show HapticIntensity;
import 'package:material_ui/material_ui.dart'
    show
        Border,
        BorderRadius,
        BoxDecoration,
        BuildContext,
        Column,
        DecoratedBox,
        Feedback,
        MainAxisSize,
        MaterialTapTargetSize,
        RadioGroup,
        RadioListTile,
        Radius,
        StatelessWidget,
        Theme,
        ThemeMode,
        VisualDensity,
        Widget;
import 'package:theme_mode_widget/src/theme_mode_cubit.dart'
    show ThemeModeCubit;

const BorderRadius _borderRadius = BorderRadius.all(Radius.circular(8));

/// How much larger than its default size each radio button is drawn.
const double _radioScale = 1.8;

/// A bordered column of three radio rows for choosing the app's
/// [ThemeMode].
///
/// Each row pairs a radio button with a caller-supplied label widget,
/// in the order dark, light, system, in rows at least 48 logical pixels
/// high. A single rounded border surrounds all three. The selected
/// radio mirrors the current state of the nearest [ThemeModeCubit];
/// tapping anywhere on a row calls [ThemeModeCubit.setTheme] with
/// that row's mode.
///
/// Every tap, even on the selected row, plays [HapticIntensity.primary],
/// so it follows the app-wide haptic setting. The platform's tap sound
/// follows it too: when the setting is [HapticIntensity.none], a tap is
/// silent.
///
/// Requires a `BlocProvider<ThemeModeCubit>` and a `Material` above
/// it; it supplies neither itself.
final class ThemeModeWidget extends StatelessWidget {
  /// Creates a widget labelled by [dark], [light] and [system].
  const ThemeModeWidget({
    required this.dark,
    required this.light,
    required this.system,
    super.key,
  });

  /// Label shown beside the [ThemeMode.dark] radio.
  final Widget dark;

  /// Label shown beside the [ThemeMode.light] radio.
  final Widget light;

  /// Label shown beside the [ThemeMode.system] radio.
  final Widget system;

  void _onChanged(BuildContext context, ThemeMode? selected) {
    if (HapticIntensity.primary.resolve() != .none) {
      unawaited(Feedback.forTap(context));
    }
    HapticIntensity.primary.trigger();
    // Null means that the tapped row was already selected.
    if (selected == null) return;
    unawaited(context.read<ThemeModeCubit>().setTheme(selected));
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outline),
        borderRadius: _borderRadius,
      ),
      child: BlocBuilder<ThemeModeCubit, ThemeMode>(
        builder: (context, themeMode) => RadioGroup<ThemeMode>(
          groupValue: themeMode,
          onChanged: (selected) => _onChanged(context, selected),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ThemeModeRow(value: .dark, label: dark),
              _ThemeModeRow(value: .light, label: light),
              _ThemeModeRow(value: .system, label: system),
            ],
          ),
        ),
      ),
    );
  }
}

/// One touch-friendly radio row pairing [value] with [label].
///
/// The whole row is tappable and at least 48 logical pixels high. It is
/// toggleable only so that tapping it while selected is still reported;
/// `ThemeModeWidget` never deselects it.
final class _ThemeModeRow extends StatelessWidget {
  const new({required this.value, required this.label});

  final ThemeMode value;

  final Widget label;

  @override
  Widget build(BuildContext context) {
    return RadioListTile<ThemeMode>.adaptive(
      value: value,
      toggleable: true,
      // The change handler plays the tap sound, when the haptic allows it.
      enableFeedback: false,
      title: label,
      dense: true,
      radioScaleFactor: _radioScale,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}
