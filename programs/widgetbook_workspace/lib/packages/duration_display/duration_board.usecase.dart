// programs/widgetbook_workspace/lib/packages/duration_display/duration_board.usecase.dart
import 'package:duration_display/duration_display.dart'
    show DurationBoard, DurationBoardStyle;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

import '_shared.dart';

/// The timer board in both of its styles.
@widgetbook.UseCase(name: 'Interactive', type: DurationBoard)
Widget buildDurationBoardInteractive(BuildContext context) {
  return DurationShowcase(
    variants: {
      'Tiles': (context, value) => DurationBoard(value: value),
      'Line': (context, value) =>
          DurationBoard(value: value, style: DurationBoardStyle.line),
    },
  );
}
