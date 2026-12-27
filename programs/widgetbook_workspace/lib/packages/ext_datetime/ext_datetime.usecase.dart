// programs/widgetbook_workspace/lib/packages/ext_datetime/ext_datetime.usecase.dart

import 'package:ext_datetime/ext_datetime.dart' show DateTimeUnit, ExtDateTime;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart';

/// Starting value for every date-and-time knob.
final DateTime _initialDateTime = DateTime(2026, 1, 15, 10, 30, 45);

/// Named patterns for the `toDisplay` use case; `null` uses the default.
const Map<String, String?> _patterns = {
  'Default (uiPattern)': null,
  'yyyy-MM-dd': 'yyyy-MM-dd',
  'HH:mm:ss': 'HH:mm:ss',
  'EEEE, MMMM d, y': 'EEEE, MMMM d, y',
};

/// Anchor component for the `ext_datetime` Widgetbook use cases.
///
/// Dart extensions are not [Type]s, so Widgetbook cannot group use cases
/// under [ExtDateTime] directly. This widget exists purely to give the
/// `next`, `truncate`, `isWithin`, `isLeapYear`, `toDisplay` / `timeStamp`
/// and `unique` use cases a home in the navigation tree; it renders
/// whatever [child] it is given inside a consistent, padded frame.
class ExtDateTimeShowcase extends StatelessWidget {
  /// Creates a showcase frame around [child].
  const ExtDateTimeShowcase({required this.child, super.key});

  /// The use-case content to display.
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: child,
        ),
      ),
    ),
  );
}

/// Demonstrates [ExtDateTime.next] by showing the microseconds from an
/// editable instant to the next boundary of a chosen unit, and the
/// instant that boundary falls on.
@UseCase(name: 'next', type: ExtDateTimeShowcase)
Widget nextUseCase(BuildContext context) {
  final dateTime = context.knobs.dateTime(
    label: 'Date and time',
    initialValue: _initialDateTime,
    start: DateTime(1900),
    end: DateTime(2100, 12, 31),
  );
  final unit = context.knobs.object.dropdown<DateTimeUnit>(
    label: 'Unit',
    options: DateTimeUnit.values,
    initialOption: DateTimeUnit.hour,
    labelBuilder: (unit) => unit.name,
  );

  final microseconds = dateTime.next(unit);
  final boundary = dateTime.add(Duration(microseconds: microseconds));
  final textTheme = Theme.of(context).textTheme;

  return ExtDateTimeShowcase(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ResultTile(
          label: 'Instant',
          value: '$dateTime',
          textTheme: textTheme,
        ),
        const SizedBox(height: 24),
        _ResultTile(
          label: 'next(DateTimeUnit.${unit.name}) in microseconds',
          value: '$microseconds',
          textTheme: textTheme,
        ),
        const SizedBox(height: 24),
        _ResultTile(
          label: 'Instant plus that many microseconds',
          value: '$boundary',
          textTheme: textTheme,
        ),
      ],
    ),
  );
}

/// Demonstrates [ExtDateTime.truncate] by flooring an editable instant
/// to a chosen unit.
@UseCase(name: 'truncate', type: ExtDateTimeShowcase)
Widget truncateUseCase(BuildContext context) {
  final dateTime = context.knobs.dateTime(
    label: 'Date and time',
    initialValue: _initialDateTime,
    start: DateTime(1900),
    end: DateTime(2100, 12, 31),
  );
  final unit = context.knobs.object.dropdown<DateTimeUnit>(
    label: 'At unit',
    options: DateTimeUnit.values,
    initialOption: DateTimeUnit.hour,
    labelBuilder: (unit) => unit.name,
  );

  final textTheme = Theme.of(context).textTheme;

  return ExtDateTimeShowcase(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ResultTile(
          label: 'Instant',
          value: '$dateTime',
          textTheme: textTheme,
        ),
        const SizedBox(height: 24),
        _ResultTile(
          label: 'truncate(atDateTimeUnit: DateTimeUnit.${unit.name})',
          value: '${dateTime.truncate(atDateTimeUnit: unit)}',
          textTheme: textTheme,
        ),
      ],
    ),
  );
}

/// Demonstrates [ExtDateTime.isWithin] by comparing a fixed instant with
/// a copy shifted by an adjustable offset, against an adjustable
/// tolerance. The comparison is inclusive and ignores the offset's sign.
@UseCase(name: 'isWithin', type: ExtDateTimeShowcase)
Widget isWithinUseCase(BuildContext context) {
  final offset = context.knobs.int.slider(
    label: 'Offset (microseconds)',
    initialValue: 250,
    min: -1000,
    max: 1000,
  );
  final tolerance = context.knobs.int.slider(
    label: 'Tolerance (microseconds)',
    initialValue: 250,
    max: 1000,
  );

  final other = _initialDateTime.add(Duration(microseconds: offset));
  final isWithin = _initialDateTime.isWithin(
    other,
    tolerance: Duration(microseconds: tolerance),
  );
  final textTheme = Theme.of(context).textTheme;

  return ExtDateTimeShowcase(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ResultTile(
          label: 'Instant',
          value: '$_initialDateTime',
          textTheme: textTheme,
        ),
        const SizedBox(height: 24),
        _ResultTile(
          label: 'Other (instant shifted by $offset microseconds)',
          value: '$other',
          textTheme: textTheme,
        ),
        const SizedBox(height: 24),
        _ResultTile(
          label: 'isWithin(other, tolerance: $tolerance microseconds)',
          value: '$isWithin',
          textTheme: textTheme,
        ),
      ],
    ),
  );
}

/// Demonstrates [ExtDateTime.isLeapYear] across a range of years that
/// includes the century exceptions 1900, 2000 and 2100.
@UseCase(name: 'isLeapYear', type: ExtDateTimeShowcase)
Widget isLeapYearUseCase(BuildContext context) {
  final year = context.knobs.int.slider(
    label: 'Year',
    initialValue: 2024,
    min: 1896,
    max: 2104,
  );

  return ExtDateTimeShowcase(
    child: _ResultTile(
      label: 'DateTime($year).isLeapYear',
      value: '${DateTime(year).isLeapYear}',
      textTheme: Theme.of(context).textTheme,
    ),
  );
}

/// Demonstrates [ExtDateTime.toDisplay] and [ExtDateTime.timeStamp] side
/// by side for an editable instant.
@UseCase(name: 'toDisplay / timeStamp', type: ExtDateTimeShowcase)
Widget toDisplayUseCase(BuildContext context) {
  final dateTime = context.knobs.dateTime(
    label: 'Date and time',
    initialValue: _initialDateTime,
    start: DateTime(1900),
    end: DateTime(2100, 12, 31),
  );
  final patternName = context.knobs.object.dropdown<String>(
    label: 'Pattern',
    options: _patterns.keys.toList(),
    initialOption: _patterns.keys.first,
  );
  final showMilliseconds = context.knobs.boolean(
    label: 'Show milliseconds',
  );

  final pattern = _patterns[patternName];
  final textTheme = Theme.of(context).textTheme;

  return ExtDateTimeShowcase(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ResultTile(
          label: pattern == null ? 'toDisplay()' : "toDisplay('$pattern')",
          value: dateTime.toDisplay(pattern),
          textTheme: textTheme,
        ),
        const SizedBox(height: 24),
        _ResultTile(
          label: 'ExtDateTime.uiPattern',
          value: ExtDateTime.uiPattern,
          textTheme: textTheme,
        ),
        const SizedBox(height: 24),
        _ResultTile(
          label: 'timeStamp(showMilliseconds: $showMilliseconds)',
          value: dateTime.timeStamp(showMilliseconds: showMilliseconds),
          textTheme: textTheme,
        ),
      ],
    ),
  );
}

/// Demonstrates [ExtDateTime.unique] by calling it three times in a row
/// on each button press and listing the microsecond values returned,
/// which always increase.
@UseCase(name: 'unique', type: ExtDateTimeShowcase)
Widget uniqueUseCase(BuildContext context) {
  return const ExtDateTimeShowcase(child: _UniqueDemo());
}

/// Calls [ExtDateTime.unique] in batches and shows the latest batch.
class _UniqueDemo extends StatefulWidget {
  const _UniqueDemo();

  @override
  State<_UniqueDemo> createState() => _UniqueDemoState();
}

class _UniqueDemoState extends State<_UniqueDemo> {
  static const int _batchSize = 3;

  List<int> _batch = const [];

  void _callUnique() {
    setState(() {
      _batch = [
        for (var call = 0; call < _batchSize; call++)
          ExtDateTime.unique().microsecondsSinceEpoch,
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, microseconds) in _batch.indexed) ...[
          _ResultTile(
            label: 'Call ${index + 1}: microsecondsSinceEpoch',
            value: '$microseconds',
            textTheme: textTheme,
          ),
          const SizedBox(height: 24),
        ],
        FilledButton(
          onPressed: _callUnique,
          child: const Text('Call unique() $_batchSize times'),
        ),
      ],
    );
  }
}

/// A labelled expression/result pair used by the use cases above.
class _ResultTile extends StatelessWidget {
  const _ResultTile({
    required this.label,
    required this.value,
    required this.textTheme,
  });

  final String label;
  final String value;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: textTheme.bodySmall),
      const SizedBox(height: 4),
      SelectableText(value, style: textTheme.headlineSmall),
    ],
  );
}
