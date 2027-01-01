// packages/haptic_widget/lib/src/haptic_widget.dart
import 'dart:async' show unawaited;

import 'package:flutter_bloc/flutter_bloc.dart' show BlocBuilder, ReadContext;
import 'package:haptic_intensity/haptic_intensity.dart' show HapticIntensity;
import 'package:haptic_widget/src/haptic_cubit.dart' show HapticCubit;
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
        VisualDensity,
        Widget;

const BorderRadius _borderRadius = BorderRadius.all(Radius.circular(8));

/// How much larger than its default size each radio button is drawn.
const double _radioScale = 1.8;

/// A bordered column of radio rows for choosing the app-wide primary
/// haptic, [HapticIntensity.primaryTarget].
///
/// Each row pairs a radio button with a caller-supplied label widget,
/// in the order light, medium, heavy, selection, vibrate, success,
/// warning, error, none, in rows at least 48 logical pixels high. A single
/// rounded border surrounds them all. [HapticIntensity.primary] is not
/// offered, because it only stands for the value chosen here.
///
/// The selected radio mirrors the current state of the nearest
/// [HapticCubit]. Tapping anywhere on a row, selected or not, makes its
/// haptic the primary one through [HapticCubit.setPrimaryHaptic] and
/// plays it, so the user feels what they are choosing. The none row plays
/// neither a haptic nor the platform's tap sound.
///
/// Requires a `BlocProvider<HapticCubit>` and a `Material` above
/// it; it supplies neither itself.
final class HapticWidget extends StatelessWidget {
  /// Creates a widget labelled by [light], [medium], [heavy],
  /// [selection], [vibrate], [success], [warning], [error] and [none].
  const new({
    required this.light,
    required this.medium,
    required this.heavy,
    required this.selection,
    required this.vibrate,
    required this.success,
    required this.warning,
    required this.error,
    required this.none,
    super.key,
  });

  /// Label shown beside the [HapticIntensity.lightImpact] radio.
  final Widget light;

  /// Label shown beside the [HapticIntensity.mediumImpact] radio.
  final Widget medium;

  /// Label shown beside the [HapticIntensity.heavyImpact] radio.
  final Widget heavy;

  /// Label shown beside the [HapticIntensity.selectionClick] radio.
  final Widget selection;

  /// Label shown beside the [HapticIntensity.vibrate] radio.
  final Widget vibrate;

  /// Label shown beside the [HapticIntensity.successNotification] radio.
  final Widget success;

  /// Label shown beside the [HapticIntensity.warningNotification] radio.
  final Widget warning;

  /// Label shown beside the [HapticIntensity.errorNotification] radio.
  final Widget error;

  /// Label shown beside the [HapticIntensity.none] radio.
  final Widget none;

  /// Sets and plays the tapped haptic.
  ///
  /// [selected] is null when the tapped row was already selected, which
  /// makes the cubit's current state the tapped haptic.
  void _onChanged(BuildContext context, HapticIntensity? selected) {
    final cubit = context.read<HapticCubit>();
    final tapped = selected ?? cubit.state;
    unawaited(cubit.setPrimaryHaptic(tapped));
    if (tapped != .none) unawaited(Feedback.forTap(context));
    tapped.trigger();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outline),
        borderRadius: _borderRadius,
      ),
      child: BlocBuilder<HapticCubit, HapticIntensity>(
        builder: (context, intensity) => RadioGroup<HapticIntensity>(
          groupValue: intensity,
          onChanged: (selected) => _onChanged(context, selected),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PrimaryHapticRow(value: .lightImpact, label: light),
              _PrimaryHapticRow(value: .mediumImpact, label: medium),
              _PrimaryHapticRow(value: .heavyImpact, label: heavy),
              _PrimaryHapticRow(value: .selectionClick, label: selection),
              _PrimaryHapticRow(value: .vibrate, label: vibrate),
              _PrimaryHapticRow(value: .successNotification, label: success),
              _PrimaryHapticRow(value: .warningNotification, label: warning),
              _PrimaryHapticRow(value: .errorNotification, label: error),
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
/// The whole row is tappable and at least 48 logical pixels high. It is
/// toggleable only so that tapping it while selected is still reported;
/// `HapticWidget` never deselects it.
final class _PrimaryHapticRow extends StatelessWidget {
  const new({required this.value, required this.label});

  final HapticIntensity value;

  final Widget label;

  @override
  Widget build(BuildContext context) {
    return RadioListTile<HapticIntensity>.adaptive(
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
