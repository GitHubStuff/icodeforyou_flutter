// programs/widgetbook_workspace/lib/packages/datetime_delta/datetime_delta.usecase.dart
import 'package:boundary_timer/boundary_timer.dart' show BoundaryTimer;
import 'package:datetime_delta/datetime_delta.dart' show DateTimeDelta;
import 'package:ext_datetime/ext_datetime.dart' show DateTimeUnit;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart';

/// A span that differs in every unit, shared by the galleries.
final DateTime _spanStart = DateTime.utc(2024, 1, 15, 10, 30);
final DateTime _spanEnd = DateTime.utc(2026, 3, 20, 8, 15, 42, 500, 250);

/// Both instants and every option on a knob, with each component listed.
@UseCase(name: 'Interactive', type: DateTimeDelta)
Widget buildDateTimeDeltaInteractive(BuildContext context) {
  final startTime = _utcKnob(
    context,
    label: 'startTime (UTC)',
    initialValue: DateTime(2024, 1, 15, 10, 30),
  );
  final endTime = _utcKnob(
    context,
    label: 'endTime (UTC)',
    initialValue: DateTime(2026, 3, 20, 8, 15),
  );
  final firstUnit = context.knobs.object.dropdown<DateTimeUnit>(
    label: 'firstDateTimeUnit',
    options: DateTimeUnit.values,
    initialOption: DateTimeUnit.year,
    labelBuilder: (unit) => unit.name,
  );
  // A precision coarser than the first unit is an ArgumentError, so only the
  // valid ones are offered.
  final precisions = firstUnit.sublist().toList();
  final precision = context.knobs.object.dropdown<DateTimeUnit>(
    label: 'precision',
    options: precisions,
    initialOption: precisions.contains(DateTimeUnit.second)
        ? DateTimeUnit.second
        : precisions.first,
    labelBuilder: (unit) => unit.name,
  );
  final truncate = context.knobs.boolean(label: 'truncate', initialValue: true);

  final delta = DateTimeDelta.delta(
    startTime: startTime,
    endTime: endTime,
    firstDateTimeUnit: firstUnit,
    precision: precision,
    truncate: truncate,
  );

  return _Stage(
    description: 'null marks a unit that was not reported.',
    children: [
      _ResultTile(label: 'toString()', value: '$delta'),
      const Divider(),
      _ResultTile(label: 'isFuture', value: '${delta.isFuture}'),
      _ResultTile(label: 'years', value: '${delta.years}'),
      _ResultTile(label: 'months', value: '${delta.months}'),
      _ResultTile(label: 'days', value: '${delta.days}'),
      _ResultTile(label: 'hours', value: '${delta.hours}'),
      _ResultTile(label: 'minutes', value: '${delta.minutes}'),
      _ResultTile(label: 'seconds', value: '${delta.seconds}'),
      _ResultTile(label: 'milliseconds', value: '${delta.milliseconds}'),
      _ResultTile(label: 'microseconds', value: '${delta.microseconds}'),
    ],
  );
}

/// No end time, so the delta runs up to now and grows every second.
@UseCase(name: 'Live', type: DateTimeDelta)
Widget buildDateTimeDeltaLive(BuildContext context) => const _LiveDelta();

/// One span at each precision, from years down to microseconds.
@UseCase(name: 'Precision Gallery', type: DateTimeDelta)
Widget buildDateTimeDeltaPrecisionGallery(BuildContext context) {
  return _Stage(
    description: '$_spanStart to $_spanEnd, at each precision.',
    children: [
      for (final unit in DateTimeUnit.values)
        _DeltaTile(
          label: unit.name,
          delta: DateTimeDelta.delta(
            startTime: _spanStart,
            endTime: _spanEnd,
            precision: unit,
          ),
        ),
    ],
  );
}

/// One span counted from each first unit, so always the same length of time.
@UseCase(name: 'First Unit Gallery', type: DateTimeDelta)
Widget buildDateTimeDeltaFirstUnitGallery(BuildContext context) {
  return _Stage(
    description: '$_spanStart to $_spanEnd, counted from each unit.',
    children: [
      for (final unit in DateTimeUnit.values)
        _DeltaTile(
          label: unit.name,
          delta: DateTimeDelta.delta(
            startTime: _spanStart,
            endTime: _spanEnd,
            firstDateTimeUnit: unit,
            precision: DateTimeUnit.usec,
          ),
        ),
    ],
  );
}

/// Spans where month lengths and leap years decide the answer.
@UseCase(name: 'Calendar Gallery', type: DateTimeDelta)
Widget buildDateTimeDeltaCalendarGallery(BuildContext context) {
  final spans = [
    (
      label: '31 Jan to 1 Mar 2025',
      start: DateTime.utc(2025, 1, 31),
      end: DateTime.utc(2025, 3),
    ),
    (
      label: '31 Jan to 1 Mar 2024, a leap year',
      start: DateTime.utc(2024, 1, 31),
      end: DateTime.utc(2024, 3),
    ),
    (
      label: '29 Feb 2024 to 28 Feb 2025',
      start: DateTime.utc(2024, 2, 29),
      end: DateTime.utc(2025, 2, 28),
    ),
    (
      label: '29 Feb 2024 to 1 Mar 2025',
      start: DateTime.utc(2024, 2, 29),
      end: DateTime.utc(2025, 3),
    ),
    (
      label: 'Last second of 2025',
      start: DateTime.utc(2025, 12, 31, 23, 59, 59),
      end: DateTime.utc(2026),
    ),
  ];

  return _Stage(
    description: 'Days are borrowed from real months, not from 30-day ones.',
    children: [
      for (final (:label, :start, :end) in spans)
        _DeltaTile(
          label: label,
          delta: DateTimeDelta.delta(startTime: start, endTime: end),
        ),
    ],
  );
}

/// The same span forwards and backwards, and a span of nothing.
@UseCase(name: 'Direction Gallery', type: DateTimeDelta)
Widget buildDateTimeDeltaDirectionGallery(BuildContext context) {
  return _Stage(
    description: 'Only isFuture and the minus sign carry the direction.',
    children: [
      _DeltaTile(
        label: 'Start before end',
        delta: DateTimeDelta.delta(startTime: _spanStart, endTime: _spanEnd),
      ),
      _DeltaTile(
        label: 'Start after end',
        delta: DateTimeDelta.delta(startTime: _spanEnd, endTime: _spanStart),
      ),
      _DeltaTile(
        label: 'Identical instants',
        delta: DateTimeDelta.delta(startTime: _spanStart, endTime: _spanStart),
      ),
    ],
  );
}

/// The date and time picked on a knob, read as UTC.
///
/// The knob returns a local [DateTime], which [DateTimeDelta.delta] rejects.
/// Its clock fields are kept as they are, so what the knob shows is what is
/// used.
DateTime _utcKnob(
  BuildContext context, {
  required String label,
  required DateTime initialValue,
}) {
  final picked = context.knobs.dateTime(
    label: label,
    initialValue: initialValue,
    start: DateTime(1900),
    end: DateTime(2100),
  );
  return DateTime.utc(
    picked.year,
    picked.month,
    picked.day,
    picked.hour,
    picked.minute,
  );
}

/// The time since this widget was first shown.
final class _LiveDelta extends StatefulWidget {
  const _LiveDelta();

  @override
  State<_LiveDelta> createState() => _LiveDeltaState();
}

final class _LiveDeltaState extends State<_LiveDelta> {
  final DateTime _openedAt = DateTime.now().toUtc();
  late final BoundaryTimer _timer;

  @override
  void initState() {
    super.initState();
    _timer = BoundaryTimer(unit: DateTimeUnit.second, onTick: _onTick)..start();
  }

  @override
  void dispose() {
    _timer.stop();
    super.dispose();
  }

  bool _onTick() {
    setState(() {});
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return _Stage(
      description: 'endTime is omitted, so it defaults to now.',
      children: [
        _DeltaTile(
          label: 'Open for',
          delta: DateTimeDelta.delta(startTime: _openedAt),
        ),
      ],
    );
  }
}

/// Backdrop with a [description] above its [children].
final class _Stage extends StatelessWidget {
  const _Stage({required this.description, required this.children});

  final String description;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(description, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A label and the text of a [DateTimeDelta] on one row.
final class _DeltaTile extends StatelessWidget {
  const _DeltaTile({required this.label, required this.delta});

  final String label;
  final DateTimeDelta delta;

  @override
  Widget build(BuildContext context) {
    return _ResultTile(label: label, value: '$delta');
  }
}

/// A label and a value on one row, each wrapping within its half.
final class _ResultTile extends StatelessWidget {
  const _ResultTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        spacing: 16,
        children: [
          Expanded(child: Text(label)),
          Expanded(child: Text(value, textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}
