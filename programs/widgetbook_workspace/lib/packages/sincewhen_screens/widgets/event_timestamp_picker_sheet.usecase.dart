// programs/widgetbook_workspace/lib/packages/sincewhen_screens/widgets/event_timestamp_picker_sheet.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:sincewhen_screens/sincewhen_screens.dart'
    show EventTimestampPickerSheet;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/sincewhen_screens/class_stage.dart'
    show ClassStage, FactCard;

final DateTime _initial = DateTime(2024, 7, 14, 18, 27);

/// [EventTimestampPickerSheet] opened by a button, above what it returned.
@widgetbook.UseCase(name: 'Interactive', type: EventTimestampPickerSheet)
Widget buildEventTimestampPickerSheetInteractive(BuildContext context) =>
    const _SheetDemo();

class _SheetDemo extends StatefulWidget {
  const new();

  @override
  State<_SheetDemo> createState() => _SheetDemoState();
}

class _SheetDemoState extends State<_SheetDemo> {
  String _result = 'not opened yet';

  Future<void> _open() async {
    final picked = await EventTimestampPickerSheet.show(
      context,
      initialDateTime: _initial,
    );
    if (!mounted) return;
    setState(() => _result = picked == null ? 'null (cancelled)' : '$picked');
  }

  @override
  Widget build(BuildContext context) => ClassStage(
    children: [
      FilledButton(onPressed: _open, child: const Text('show')),
      FactCard(title: 'EventTimestampPickerSheet', facts: {'result': _result}),
    ],
  );
}
