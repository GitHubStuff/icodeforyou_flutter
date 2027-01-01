// programs/widgetbook_workspace/lib/packages/time_spans/interval.usecase.dart

// Flutter has an animation curve that is also called Interval.
import 'package:material_ui/material_ui.dart' hide Interval;
import 'package:time_spans/time_spans.dart' show Interval;
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

final DateTime _first = DateTime(2000);
final DateTime _last = DateTime(2050);

/// [Interval.exact] between two times chosen with knobs.
///
/// It is negative when the end is before the start.
@widgetbook.UseCase(name: 'exact', type: Interval)
Widget buildIntervalExact(BuildContext context) {
  final interval = _SampleInterval(
    context.knobs.dateTime(
      label: 'Start',
      initialValue: DateTime(2027),
      start: _first,
      end: _last,
    ),
    context.knobs.dateTime(
      label: 'End',
      initialValue: DateTime(2028),
      start: _first,
      end: _last,
    ),
  );
  final exact = interval.exact;

  return Material(
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Text('start: ${interval.start}'),
          Text('end: ${interval.end}'),
          Text(
            'exact: ${exact.inDays} days',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Text('$exact'),
        ],
      ),
    ),
  );
}

/// The smallest possible [Interval], which is abstract and needs a subtype.
final class _SampleInterval extends Interval {
  const new(super.start, super.end);
}
