// programs/widgetbook_workspace/lib/packages/datetime_popover_pickers/time_picker.usecase.dart
import 'package:datetime_popover_pickers/datetime_popover_pickers.dart'
    show PickerSize, TimePicker;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// Fixed starting point so every use case opens on the same wheels.
final DateTime _initialTime = DateTime(2024, 12, 21, 1, 47, 22);

/// Named colour choices for the interactive knob; `null` keeps the theme's.
const Map<String, Color?> _palette = {
  'Default': null,
  'Blue': Colors.blue,
  'Green': Colors.green,
  'Orange': Colors.orange,
  'Pink': Colors.pink,
  'Purple': Colors.purple,
  'Red': Colors.red,
};

/// Interactive use case: every constructor parameter exposed as a knob.
///
/// The value under the picker is the last one it emitted.
@widgetbook.UseCase(name: 'Interactive', type: TimePicker)
Widget buildTimePickerInteractive(BuildContext context) {
  final size = context.knobs.object.dropdown<PickerSize>(
    label: 'Size',
    options: PickerSize.values,
    initialOption: PickerSize.small,
    labelBuilder: (size) => size.name,
  );

  final initialTime = context.knobs.dateTime(
    label: 'Initial time',
    initialValue: _initialTime,
    start: DateTime(1800),
    end: DateTime(2100, 12, 31),
  );

  final showSeconds = context.knobs.boolean(
    label: 'Show seconds',
    initialValue: true,
  );

  final colorName = context.knobs.object.dropdown<String>(
    label: 'Text colour',
    options: _palette.keys.toList(),
    initialOption: 'Default',
  );

  final bold = context.knobs.boolean(label: 'Bold text');

  return _Stage(
    // The picker reads its initial time, and whether that time keeps
    // its seconds, once, when its state is created; a new key rebuilds
    // that state, and clears the readout, when either changes.
    child: _Readout(
      key: ValueKey<(DateTime, bool)>((initialTime, showSeconds)),
      builder: (onChanged) => TimePicker(
        size: size,
        initialTime: initialTime,
        showSeconds: showSeconds,
        textStyle: TextStyle(
          color: _palette[colorName],
          fontWeight: bold ? FontWeight.w600 : null,
        ),
        onTimeChanged: onChanged,
      ),
    ),
  );
}

/// Gallery use case: one picker per [PickerSize] preset.
@widgetbook.UseCase(name: 'Size Gallery', type: TimePicker)
Widget buildTimePickerSizeGallery(BuildContext context) {
  return _Stage(
    child: Wrap(
      spacing: 48,
      runSpacing: 48,
      alignment: WrapAlignment.center,
      children: [
        for (final size in PickerSize.values)
          _Labelled(
            label: size.name,
            child: TimePicker(
              size: size,
              initialTime: _initialTime,
              showSeconds: true,
              onTimeChanged: _ignoreTime,
            ),
          ),
      ],
    ),
  );
}

/// Gallery use case: the same time with and without the seconds wheel.
@widgetbook.UseCase(name: 'Seconds Gallery', type: TimePicker)
Widget buildTimePickerSecondsGallery(BuildContext context) {
  const variants = {'With seconds': true, 'Without seconds': false};

  return _Stage(
    child: Wrap(
      spacing: 48,
      runSpacing: 48,
      alignment: WrapAlignment.center,
      children: [
        for (final entry in variants.entries)
          _Labelled(
            label: entry.key,
            child: _Readout(
              builder: (onChanged) => TimePicker(
                size: PickerSize.medium,
                initialTime: _initialTime,
                showSeconds: entry.value,
                onTimeChanged: onChanged,
              ),
            ),
          ),
      ],
    ),
  );
}

/// Gallery use case: the two ends of the 12-hour clock, where hour 12
/// maps to 0 (AM) and to 12 (PM).
@widgetbook.UseCase(name: 'Midnight And Noon', type: TimePicker)
Widget buildTimePickerMidnightAndNoon(BuildContext context) {
  final times = {
    'Midnight': DateTime(2024, 12, 21),
    'Noon': DateTime(2024, 12, 21, 12),
  };

  return _Stage(
    child: Wrap(
      spacing: 48,
      runSpacing: 48,
      alignment: WrapAlignment.center,
      children: [
        for (final entry in times.entries)
          _Labelled(
            label: entry.key,
            child: _Readout(
              builder: (onChanged) => TimePicker(
                size: PickerSize.medium,
                initialTime: entry.value,
                showSeconds: false,
                onTimeChanged: onChanged,
              ),
            ),
          ),
      ],
    ),
  );
}

/// Satisfies the required callback where a use case shows no readout.
void _ignoreTime(DateTime time) {}

/// Builds a picker and shows the last value it emitted beneath it.
class _Readout extends StatefulWidget {
  const _Readout({required this.builder, super.key});

  /// Builds the picker, wiring [ValueChanged] to its change callback.
  final Widget Function(ValueChanged<DateTime> onChanged) builder;

  @override
  State<_Readout> createState() => _ReadoutState();
}

class _ReadoutState extends State<_Readout> {
  DateTime? _emitted;

  void _onChanged(DateTime value) => setState(() => _emitted = value);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 24,
      children: [
        widget.builder(_onChanged),
        Text(
          _emitted?.toString() ?? 'Scroll a wheel to emit a value',
          style: Theme.of(context).textTheme.labelLarge,
        ),
      ],
    );
  }
}

/// A gallery entry: [child] above a [label] naming what it shows.
class _Labelled extends StatelessWidget {
  const _Labelled({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        child,
        Text(label, style: Theme.of(context).textTheme.labelMedium),
      ],
    );
  }
}

/// Centred, padded, scrollable backdrop shared by every use case.
class _Stage extends StatelessWidget {
  const _Stage({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(48),
        child: child,
      ),
    );
  }
}
