// programs/widgetbook_workspace/lib/packages/datetime_popover_pickers/date_picker.usecase.dart
import 'package:datetime_popover_pickers/datetime_popover_pickers.dart'
    show DatePicker, PickerSize;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// Fixed starting point so every use case opens on the same wheels.
final DateTime _initialDate = DateTime(2024, 12, 21, 1, 47, 22);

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
@widgetbook.UseCase(name: 'Interactive', type: DatePicker)
Widget buildDatePickerInteractive(BuildContext context) {
  final size = context.knobs.object.dropdown<PickerSize>(
    label: 'Size',
    options: PickerSize.values,
    initialOption: PickerSize.small,
    labelBuilder: (size) => size.name,
  );

  final initialDate = context.knobs.dateTime(
    label: 'Initial date',
    initialValue: _initialDate,
    start: DateTime(DatePicker.defaultMinimumYear),
    end: DateTime(DatePicker.defaultMaximumYear, 12, 31),
  );

  final minimumYear = context.knobs.int.slider(
    label: 'Minimum year',
    initialValue: DatePicker.defaultMinimumYear,
    min: DatePicker.defaultMinimumYear,
    max: 2000,
  );

  final maximumYear = context.knobs.int.slider(
    label: 'Maximum year',
    initialValue: DatePicker.defaultMaximumYear,
    min: 2000,
    max: DatePicker.defaultMaximumYear,
  );

  final colorName = context.knobs.object.dropdown<String>(
    label: 'Text colour',
    options: _palette.keys.toList(),
    initialOption: 'Default',
  );

  final bold = context.knobs.boolean(label: 'Bold text');

  return _Stage(
    // The picker reads its initial date and year range once, when its
    // state is created; a new key rebuilds that state, and clears the
    // readout, when any of them changes.
    child: _Readout(
      key: ValueKey<(DateTime, int, int)>(
        (initialDate, minimumYear, maximumYear),
      ),
      builder: (onChanged) => DatePicker(
        size: size,
        initialDate: initialDate,
        minimumYear: minimumYear,
        maximumYear: maximumYear,
        textStyle: TextStyle(
          color: _palette[colorName],
          fontWeight: bold ? FontWeight.w600 : null,
        ),
        onDateChanged: onChanged,
      ),
    ),
  );
}

/// Gallery use case: one picker per [PickerSize] preset.
@widgetbook.UseCase(name: 'Size Gallery', type: DatePicker)
Widget buildDatePickerSizeGallery(BuildContext context) {
  return _Stage(
    child: Wrap(
      spacing: 48,
      runSpacing: 48,
      alignment: WrapAlignment.center,
      children: [
        for (final size in PickerSize.values)
          _Labelled(
            label: size.name,
            child: DatePicker(
              size: size,
              initialDate: _initialDate,
              onDateChanged: _ignoreDate,
            ),
          ),
      ],
    ),
  );
}

/// Preset use case: opens on 29 Feb 2024. Move the year off a leap year
/// and the day wheel snaps back to the 28th.
@widgetbook.UseCase(name: 'Leap Day', type: DatePicker)
Widget buildDatePickerLeapDay(BuildContext context) {
  return _Stage(
    child: _Readout(
      builder: (onChanged) => DatePicker(
        size: PickerSize.medium,
        initialDate: DateTime(2024, 2, 29),
        onDateChanged: onChanged,
      ),
    ),
  );
}

/// Preset use case: a year wheel limited to 2024 through 2026.
@widgetbook.UseCase(name: 'Narrow Year Range', type: DatePicker)
Widget buildDatePickerNarrowYearRange(BuildContext context) {
  return _Stage(
    child: _Readout(
      builder: (onChanged) => DatePicker(
        size: PickerSize.medium,
        initialDate: _initialDate,
        minimumYear: 2024,
        maximumYear: 2026,
        onDateChanged: onChanged,
      ),
    ),
  );
}

/// Satisfies the required callback where a use case shows no readout.
void _ignoreDate(DateTime date) {}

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
