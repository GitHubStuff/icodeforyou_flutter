// packages/theme_mode_widget/lib/src/theme_mode_widget.dart
import 'dart:async' show unawaited;

import 'package:flutter_bloc/flutter_bloc.dart' show BlocBuilder, ReadContext;
import 'package:material_ui/material_ui.dart'
    show
        Border,
        BorderRadius,
        BoxDecoration,
        BuildContext,
        Column,
        DecoratedBox,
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
import 'package:theme_mode_widget/src/theme_mode_cubit.dart' show ThemeModeCubit;

const BorderRadius _borderRadius = BorderRadius.all(Radius.circular(8));

/// A bordered column of three radio rows for choosing the app's
/// [ThemeMode].
///
/// Each row pairs a radio button with a caller-supplied label widget,
/// in the order dark, light, system, at the smallest height the rows
/// allow. A single rounded border surrounds all three. The selected
/// radio mirrors the current state of the nearest [ThemeModeCubit];
/// tapping anywhere on a row calls [ThemeModeCubit.setTheme] with
/// that row's mode.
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

/// One minimum-height radio row pairing [value] with [label].
final class _ThemeModeRow extends StatelessWidget {
  const _ThemeModeRow({required this.value, required this.label});

  final ThemeMode value;

  final Widget label;

  @override
  Widget build(BuildContext context) {
    return RadioListTile<ThemeMode>.adaptive(
      value: value,
      title: label,
      dense: true,
      visualDensity: const VisualDensity(
        vertical: VisualDensity.minimumDensity,
      ),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}
