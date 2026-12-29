// packages/duration_display/example/lib/src/rate_control.dart

import 'package:material_ui/material_ui.dart';

/// Buttons for the speed of the clock, where a negative one runs backwards.
class RateControl extends StatelessWidget {
  /// Creates buttons that show [rate], which must be one of [rates].
  const new({required this.rate, required this.onChanged, super.key});

  /// The speeds on offer.
  static const List<double> rates = [-1, -0.5, 1, 2];

  /// The current speed.
  final double rate;

  /// Called with the new speed when it changes.
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 8,
    children: [
      const Text('rate'),
      SegmentedButton<double>(
        showSelectedIcon: false,
        segments: [
          for (final rate in rates)
            ButtonSegment(value: rate, label: Text(_label(rate))),
        ],
        selected: {rate},
        onSelectionChanged: (selection) => onChanged(selection.single),
      ),
    ],
  );

  /// Without the `.0` that whole numbers have on some platforms.
  static String _label(double rate) =>
      rate == rate.roundToDouble() ? '${rate.round()}' : '$rate';
}
