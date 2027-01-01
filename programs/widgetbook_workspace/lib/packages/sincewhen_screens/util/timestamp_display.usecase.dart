// programs/widgetbook_workspace/lib/packages/sincewhen_screens/util/timestamp_display.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:sincewhen_screens/sincewhen_screens.dart' show TimestampDisplay;
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/sincewhen_screens/class_stage.dart'
    show ClassStage, FactCard;

/// A timestamp as [TimestampDisplay] writes it, and what stands in for a
/// missing one.
@widgetbook.UseCase(name: 'Formats', type: TimestampDisplay)
Widget buildTimestampDisplayFormats(BuildContext context) {
  final time = context.knobs.dateTime(
    label: 'Time',
    initialValue: DateTime(2024, 7, 14, 18, 27, 47),
    start: DateTime(2000),
    end: DateTime(2050),
  );
  final timestamp = time.microsecondsSinceEpoch;

  return ClassStage(
    children: [
      FactCard(
        title: 'TimestampDisplay',
        facts: {
          'format': TimestampDisplay.format(timestamp),
          'formatOrPlaceholder(null)': TimestampDisplay.formatOrPlaceholder(
            null,
          ),
          "formatOrPlaceholder(null, placeholder: 'Never')":
              TimestampDisplay.formatOrPlaceholder(null, placeholder: 'Never'),
        },
      ),
    ],
  );
}
