// programs/widgetbook_workspace/lib/packages/time_spans/datetime_order.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:time_spans/time_spans.dart' show DateTimeOrder;
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

final DateTime _first = DateTime(2000);
final DateTime _last = DateTime(2050);
final DateTime _initial = DateTime(2027);

/// [DateTimeOrder.direction] for two times chosen with knobs.
@widgetbook.UseCase(name: 'direction', type: DateTimeOrder)
Widget buildDateTimeOrderDirection(BuildContext context) {
  final start = context.knobs.dateTime(
    label: 'Start event',
    initialValue: _initial,
    start: _first,
    end: _last,
  );
  final end = context.knobs.dateTime(
    label: 'End event',
    initialValue: DateTime(2028),
    start: _first,
    end: _last,
  );
  final textTheme = Theme.of(context).textTheme;

  return Material(
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Text('$start is'),
          Text(
            DateTimeOrder.direction(start, end).name,
            style: textTheme.headlineMedium,
          ),
          Text('$end'),
        ],
      ),
    ),
  );
}
