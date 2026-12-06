// programs/widgetbook_workspace/lib/packages/ext_datetime/datetime_delta.usecase.dart
import 'package:ext_datetime/ext_datetime.dart'
    show DateTimeDelta, DateTimeUnit;
import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// Fixed span so the direction and window galleries measure the same
/// two instants.
final DateTime _spanStart = DateTime.utc(2024, 1, 15, 10, 30);

/// The later end of the fixed span.
final DateTime _spanEnd = DateTime.utc(2026, 3, 20, 8, 15);

/// A reporting window: the arguments of `DateTimeDelta.delta` that
/// decide which components are visible.
typedef _Window = ({
  DateTimeUnit first,
  DateTimeUnit precision,
  bool truncate,
});

/// Start and end instants for the calendar gallery.
typedef _Span = ({DateTime start, DateTime end});

/// Interactive use case: every argument of `DateTimeDelta.delta` exposed
/// as a knob.
///
/// The date and time shown in each knob is read as UTC, because `delta`
/// rejects local instants.
@widgetbook.UseCase(name: 'Interactive', type: DateTimeDelta)
Widget buildDateTimeDeltaInteractive(BuildContext context) {
  final startTime = context.knobs.dateTime(
    label: 'Start time (UTC)',
    initialValue: DateTime(2024, 1, 15, 10, 30),
    start: DateTime(1900),
    end: DateTime(2100, 12, 31),
  );

  final endTime = context.knobs.dateTime(
    label: 'End time (UTC)',
    initialValue: DateTime(2026, 3, 20, 8, 15),
    start: DateTime(1900),
    end: DateTime(2100, 12, 31),
  );

  final first = context.knobs.object.dropdown<DateTimeUnit>(
    label: 'First unit',
    options: DateTimeUnit.values,
    initialOption: DateTimeUnit.year,
    labelBuilder: (unit) => unit.name,
  );

  final precision = context.knobs.object.dropdown<DateTimeUnit>(
    label: 'Precision',
    options: DateTimeUnit.values,
    initialOption: DateTimeUnit.second,
    labelBuilder: (unit) => unit.name,
  );

  final truncate = context.knobs.boolean(
    label: 'Truncate',
    initialValue: true,
  );

  return _Stage(
    child: _DeltaDemo(
      startTime: _readAsUtc(startTime),
      endTime: _readAsUtc(endTime),
      window: (first: first, precision: precision, truncate: truncate),
    ),
  );
}

/// Gallery use case: spans whose day count depends on real month
/// lengths and leap years.
@widgetbook.UseCase(name: 'Calendar Gallery', type: DateTimeDelta)
Widget buildDateTimeDeltaCalendarGallery(BuildContext context) {
  final spans = <String, _Span>{
    'Jan 31 23:00 to Mar 1, 2026': (
      start: DateTime.utc(2026, 1, 31, 23),
      end: DateTime.utc(2026, 3),
    ),
    'Jan 31 23:00 to Mar 1, 2024 (leap year)': (
      start: DateTime.utc(2024, 1, 31, 23),
      end: DateTime.utc(2024, 3),
    ),
    'Feb 29, 2024 to Feb 28, 2025': (
      start: DateTime.utc(2024, 2, 29),
      end: DateTime.utc(2025, 2, 28),
    ),
    'Mar 31 to May 1, 2026': (
      start: DateTime.utc(2026, 3, 31),
      end: DateTime.utc(2026, 5),
    ),
  };

  return _Stage(
    child: Wrap(
      spacing: 48,
      runSpacing: 48,
      alignment: WrapAlignment.center,
      children: [
        for (final entry in spans.entries)
          _Labelled(
            label: entry.key,
            child: _DeltaDemo(
              startTime: entry.value.start,
              endTime: entry.value.end,
              showComponents: false,
            ),
          ),
      ],
    ),
  );
}

/// Gallery use case: the same two instants measured in each direction,
/// and an instant measured against itself.
@widgetbook.UseCase(name: 'Direction Gallery', type: DateTimeDelta)
Widget buildDateTimeDeltaDirectionGallery(BuildContext context) {
  final spans = <String, _Span>{
    'Start before end': (start: _spanStart, end: _spanEnd),
    'Start after end': (start: _spanEnd, end: _spanStart),
    'Identical instants': (start: _spanStart, end: _spanStart),
  };

  return _Stage(
    child: Wrap(
      spacing: 48,
      runSpacing: 48,
      alignment: WrapAlignment.center,
      children: [
        for (final entry in spans.entries)
          _Labelled(
            label: entry.key,
            child: _DeltaDemo(
              startTime: entry.value.start,
              endTime: entry.value.end,
            ),
          ),
      ],
    ),
  );
}

/// Gallery use case: one span reported through different windows.
/// Narrowing the window hides components; it never moves their
/// magnitude into another unit.
@widgetbook.UseCase(name: 'Window Gallery', type: DateTimeDelta)
Widget buildDateTimeDeltaWindowGallery(BuildContext context) {
  const windows = <String, _Window>{
    'year to second (default)': _defaultWindow,
    'day to minute, truncate on': (
      first: DateTimeUnit.day,
      precision: DateTimeUnit.minute,
      truncate: true,
    ),
    'day to minute, truncate off': (
      first: DateTimeUnit.day,
      precision: DateTimeUnit.minute,
      truncate: false,
    ),
    'hour to hour, truncate off': (
      first: DateTimeUnit.hour,
      precision: DateTimeUnit.hour,
      truncate: false,
    ),
  };

  return _Stage(
    child: Wrap(
      spacing: 48,
      runSpacing: 48,
      alignment: WrapAlignment.center,
      children: [
        for (final entry in windows.entries)
          _Labelled(
            label: entry.key,
            child: _DeltaDemo(
              startTime: _spanStart,
              endTime: _spanEnd,
              window: entry.value,
            ),
          ),
      ],
    ),
  );
}

/// The window `DateTimeDelta.delta` uses when none is given.
const _Window _defaultWindow = (
  first: DateTimeUnit.year,
  precision: DateTimeUnit.second,
  truncate: true,
);

/// Reads the calendar fields of [value] as a UTC instant, so the date
/// and time shown in a knob are the ones measured.
DateTime _readAsUtc(DateTime value) => DateTime.utc(
  value.year,
  value.month,
  value.day,
  value.hour,
  value.minute,
  value.second,
  value.millisecond,
  value.microsecond,
);

/// Computes the delta between [startTime] and [endTime] through
/// [window] and shows its `toString()`, with every component beneath it
/// when [showComponents] is `true`.
///
/// A window whose first unit is finer than its precision is one `delta`
/// rejects; that case shows a message in place of a result.
class _DeltaDemo extends StatelessWidget {
  const _DeltaDemo({
    required this.startTime,
    required this.endTime,
    this.window = _defaultWindow,
    this.showComponents = true,
  });

  final DateTime startTime;
  final DateTime endTime;
  final _Window window;
  final bool showComponents;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (window.first.index > window.precision.index) {
      return Text(
        'First unit (${window.first.name}) must not be finer than '
        'precision (${window.precision.name}).',
        style: theme.textTheme.bodyLarge?.copyWith(
          color: theme.colorScheme.error,
        ),
      );
    }

    final delta = DateTimeDelta.delta(
      startTime: startTime,
      endTime: endTime,
      firstDateTimeUnit: window.first,
      precision: window.precision,
      truncate: window.truncate,
    );

    final components = <String, Object?>{
      'years': delta.years,
      'months': delta.months,
      'days': delta.days,
      'hours': delta.hours,
      'minutes': delta.minutes,
      'seconds': delta.seconds,
      'milliseconds': delta.milliseconds,
      'microseconds': delta.microseconds,
      'isFuture': delta.isFuture,
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        Text('$delta', style: theme.textTheme.headlineMedium),
        if (showComponents)
          Table(
            defaultColumnWidth: const IntrinsicColumnWidth(),
            children: [
              for (final entry in components.entries)
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: Text(
                        entry.key,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    Text(
                      '${entry.value}',
                      textAlign: TextAlign.end,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: entry.value == null
                            ? theme.colorScheme.outline
                            : null,
                      ),
                    ),
                  ],
                ),
            ],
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
