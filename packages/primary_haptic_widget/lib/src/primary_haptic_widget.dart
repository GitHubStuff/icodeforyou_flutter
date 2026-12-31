// packages/primary_haptic_widget/lib/src/primary_haptic_widget.dart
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
        MainAxisSize,
        MaterialTapTargetSize,
        RadioGroup,
        RadioListTile,
        Radius,
        StatelessWidget,
        Theme,
        VisualDensity,
        Widget;
import 'package:primary_haptic_widget/src/primary_haptic_cubit.dart'
    show PrimaryHapticCubit;

const BorderRadius _borderRadius = BorderRadius.all(Radius.circular(8));

/// How much larger than its default size each radio button is drawn.
const double _radioScale = 1.8;

/// A bordered column of radio rows for choosing the app-wide primary
/// haptic, [HapticIntensity.primaryTarget].
///
/// Each row pairs a radio button with a caller-supplied label widget,
/// in the order light, medium, heavy, selection, vibrate, none, in rows
/// at least 48 logical pixels high. A single rounded border surrounds
/// them all. [HapticIntensity.primary] is not offered, because it only
/// stands for the value chosen here.
///
/// The selected radio mirrors the current state of the nearest
/// [PrimaryHapticCubit]. Tapping anywhere on an unselected row plays
/// that row's haptic, so the user feels what they are choosing, and
/// calls [PrimaryHapticCubit.setPrimaryHaptic] with it.
///
/// Requires a `BlocProvider<PrimaryHapticCubit>` and a `Material` above
/// it; it supplies neither itself.
final class PrimaryHapticWidget extends StatelessWidget {
  /// Creates a widget labelled by [light], [medium], [heavy],
  /// [selection], [vibrate] and [none].
  const new({
    required this.light,
    required this.medium,
    required this.heavy,
    required this.selection,
    required this.vibrate,
    required this.none,
    super.key,
  });

  /// Label shown beside the [HapticIntensity.light] radio.
  final Widget light;

  /// Label shown beside the [HapticIntensity.medium] radio.
  final Widget medium;

  /// Label shown beside the [HapticIntensity.heavy] radio.
  final Widget heavy;

  /// Label shown beside the [HapticIntensity.selection] radio.
  final Widget selection;

  /// Label shown beside the [HapticIntensity.vibrate] radio.
  final Widget vibrate;

  /// Label shown beside the [HapticIntensity.none] radio.
  final Widget none;

  void _onChanged(BuildContext context, HapticIntensity? selected) {
    if (selected == null) return;
    selected.trigger();
    unawaited(context.read<PrimaryHapticCubit>().setPrimaryHaptic(selected));
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outline),
        borderRadius: _borderRadius,
      ),
      child: BlocBuilder<PrimaryHapticCubit, HapticIntensity>(
        builder: (context, intensity) => RadioGroup<HapticIntensity>(
          groupValue: intensity,
          onChanged: (selected) => _onChanged(context, selected),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PrimaryHapticRow(value: .light, label: light),
              _PrimaryHapticRow(value: .medium, label: medium),
              _PrimaryHapticRow(value: .heavy, label: heavy),
              _PrimaryHapticRow(value: .selection, label: selection),
              _PrimaryHapticRow(value: .vibrate, label: vibrate),
              _PrimaryHapticRow(value: .none, label: none),
            ],
          ),
        ),
      ),
    );
  }
}

/// One touch-friendly radio row pairing [value] with [label].
///
/// The whole row is tappable and at least 48 logical pixels high.
final class _PrimaryHapticRow extends StatelessWidget {
  const new({required this.value, required this.label});

  final HapticIntensity value;

  final Widget label;

  @override
  Widget build(BuildContext context) {
    return RadioListTile<HapticIntensity>.adaptive(
      value: value,
      title: label,
      dense: true,
      radioScaleFactor: _radioScale,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}
