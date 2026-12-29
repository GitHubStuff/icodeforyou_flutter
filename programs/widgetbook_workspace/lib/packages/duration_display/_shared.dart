// programs/widgetbook_workspace/lib/packages/duration_display/_shared.dart
import 'package:datetime_keeper/datetime_keeper.dart' show DateTimeKeeper;
import 'package:datetime_popover_pickers/datetime_popover_pickers.dart'
    show FatPicker, PickerSize;
import 'package:duration_display/duration_display.dart'
    show DurationTicker, DurationWidgetBuilder;
import 'package:material_ui/material_ui.dart';

/// Rates on offer. A negative one runs the clock backwards.
const List<double> _rates = [-2, -1, -0.5, 0.5, 1, 1.5, 2];

/// Fixed starting points so every page opens on the same duration.
final DateTime _initialStart = DateTime(2024);
final DateTime _initialEnd = DateTime(2026, 4, 12, 6, 30, 15);

/// Runs every variant of one duration display on the same clock.
///
/// The clock starts at the picked end and runs on from there at the picked
/// rate. The controls are on the page rather than on knobs, because Widgetbook
/// rebuilds a use case from scratch when a knob changes, which would restart
/// the clock.
class DurationShowcase extends StatefulWidget {
  const new({required this.variants, super.key});

  /// The displays to show, each by the label above it.
  final Map<String, DurationWidgetBuilder> variants;

  @override
  State<DurationShowcase> createState() => _DurationShowcaseState();
}

class _DurationShowcaseState extends State<DurationShowcase> {
  final DateTimeKeeper _clock = DateTimeKeeper(reference: _initialEnd);
  DateTime _start = _initialStart;

  void _onStartChanged(DateTime start) => setState(() => _start = start);

  void _onEndChanged(DateTime end) => setState(() => _clock.jumpTo(end));

  void _onRateChanged(double rate) => setState(() => _clock.rate = rate);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 24,
          children: [
            Wrap(
              spacing: 48,
              runSpacing: 24,
              alignment: WrapAlignment.center,
              children: [
                _LabelledPicker(
                  label: 'Start',
                  initialDateTime: _initialStart,
                  onChanged: _onStartChanged,
                ),
                _LabelledPicker(
                  label: 'End',
                  initialDateTime: _initialEnd,
                  onChanged: _onEndChanged,
                ),
              ],
            ),
            _RatePicker(rate: _clock.rate, onChanged: _onRateChanged),
            const Divider(),
            for (final MapEntry(key: label, value: builder)
                in widget.variants.entries)
              _Labelled(
                label: label,
                child: DurationTicker.between(
                  start: () => _start,
                  end: _clock.now,
                  builder: builder,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A [FatPicker] that shrinks to fit a viewport narrower than its wheels.
class _LabelledPicker extends StatelessWidget {
  const new({
    required this.label,
    required this.initialDateTime,
    required this.onChanged,
  });

  final String label;
  final DateTime initialDateTime;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    return _Labelled(
      label: label,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: FatPicker(
          size: PickerSize.small,
          initialDateTime: initialDateTime,
          showSeconds: true,
          onDateTimeChanged: onChanged,
        ),
      ),
    );
  }
}

/// One chip per rate, with the current [rate] selected.
class _RatePicker extends StatelessWidget {
  const new({required this.rate, required this.onChanged});

  final double rate;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return _Labelled(
      label: 'Rate',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          for (final option in _rates)
            ChoiceChip(
              label: Text(option.toStringAsFixed(1)),
              selected: option == rate,
              onSelected: (_) => onChanged(option),
            ),
        ],
      ),
    );
  }
}

/// A [label] above the [child] it names.
class _Labelled extends StatelessWidget {
  const new({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        child,
      ],
    );
  }
}
