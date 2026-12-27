// programs/widgetbook_workspace/lib/packages/datetime_popover_pickers/fat_picker.usecase.dart
import 'package:datetime_popover_pickers/datetime_popover_pickers.dart'
    show FatPicker, PickerSize;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// Fixed starting point so every use case opens on the same wheels.
final DateTime _initialDateTime = DateTime(2024, 12, 21, 1, 47, 22);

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
/// The value under the picker is the last one it emitted. The year
/// knobs start off (`null`), which leaves the picker on its defaults.
@widgetbook.UseCase(name: 'Interactive', type: FatPicker)
Widget buildFatPickerInteractive(BuildContext context) {
  final size = context.knobs.object.dropdown<PickerSize>(
    label: 'Size',
    options: PickerSize.values,
    initialOption: PickerSize.small,
    labelBuilder: (size) => size.name,
  );

  final initialDateTime = context.knobs.dateTime(
    label: 'Initial date and time',
    initialValue: _initialDateTime,
    start: DateTime(1800),
    end: DateTime(2100, 12, 31),
  );

  final showSeconds = context.knobs.boolean(
    label: 'Show seconds',
    initialValue: true,
  );

  final minimumYear = context.knobs.intOrNull.slider(
    label: 'Minimum year',
    initialValue: null,
    min: 1800,
    max: 2000,
  );

  final maximumYear = context.knobs.intOrNull.slider(
    label: 'Maximum year',
    initialValue: null,
    min: 2000,
    max: 2100,
  );

  final colorName = context.knobs.object.dropdown<String>(
    label: 'Text colour',
    options: _palette.keys.toList(),
    initialOption: 'Default',
  );

  final bold = context.knobs.boolean(label: 'Bold text');

  return _Stage(
    // The picker and the two pickers inside it read the initial value,
    // the seconds flag and the year range once, when their state is
    // created; a new key rebuilds that state, and clears the readout,
    // when any of them changes.
    child: _Readout(
      key: ValueKey<(DateTime, bool, int?, int?)>(
        (initialDateTime, showSeconds, minimumYear, maximumYear),
      ),
      builder: (onChanged) => FatPicker(
        size: size,
        initialDateTime: initialDateTime,
        showSeconds: showSeconds,
        minimumYear: minimumYear,
        maximumYear: maximumYear,
        textStyle: TextStyle(
          color: _palette[colorName],
          fontWeight: bold ? FontWeight.w600 : null,
        ),
        onDateTimeChanged: onChanged,
      ),
    ),
  );
}

/// Gallery use case: one picker per [PickerSize] preset.
@widgetbook.UseCase(name: 'Size Gallery', type: FatPicker)
Widget buildFatPickerSizeGallery(BuildContext context) {
  return _Stage(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 48,
      children: [
        for (final size in PickerSize.values)
          _Labelled(
            label: size.name,
            child: FatPicker(
              size: size,
              initialDateTime: _initialDateTime,
              showSeconds: true,
              onDateTimeChanged: _ignoreDateTime,
            ),
          ),
      ],
    ),
  );
}

/// Gallery use case: the same value with and without the seconds wheel.
@widgetbook.UseCase(name: 'Seconds Gallery', type: FatPicker)
Widget buildFatPickerSecondsGallery(BuildContext context) {
  const variants = {'With seconds': true, 'Without seconds': false};

  return _Stage(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 48,
      children: [
        for (final entry in variants.entries)
          _Labelled(
            label: entry.key,
            child: _Readout(
              builder: (onChanged) => FatPicker(
                size: PickerSize.medium,
                initialDateTime: _initialDateTime,
                showSeconds: entry.value,
                onDateTimeChanged: onChanged,
              ),
            ),
          ),
      ],
    ),
  );
}

/// Satisfies the required callback where a use case shows no readout.
void _ignoreDateTime(DateTime dateTime) {}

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

/// Centred, padded backdrop shared by every use case. Scrolls on both
/// axes, because the larger presets are wider than a narrow viewport.
class _Stage extends StatelessWidget {
  const _Stage({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.all(48),
          child: child,
        ),
      ),
    );
  }
}
