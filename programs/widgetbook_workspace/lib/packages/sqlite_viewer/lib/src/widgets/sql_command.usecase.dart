// programs/widgetbook_workspace/lib/packages/sqlite_viewer/lib/src/widgets/sql_command.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:sqlite_viewer/sqlite_viewer.dart' show SqlCommand;
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/sqlite_viewer/class_stage.dart'
    show ClassStage, FactCard;
import 'package:widgetbook_workspace/packages/sqlite_viewer/sample_database.dart'
    show sampleTable;

/// [SqlCommand], above the last query it was asked to run.
///
/// Its editor refuses anything that could change the database.
@widgetbook.UseCase(name: 'Interactive', type: SqlCommand)
Widget buildSqlCommandInteractive(BuildContext context) => _CommandDemo(
  initialQuery: context.knobs.string(
    label: 'initialQuery',
    initialValue: 'SELECT * FROM $sampleTable',
  ),
);

class _CommandDemo extends StatefulWidget {
  const new({required this.initialQuery});

  final String initialQuery;

  @override
  State<_CommandDemo> createState() => _CommandDemoState();
}

class _CommandDemoState extends State<_CommandDemo> {
  String _executed = 'nothing yet';

  @override
  Widget build(BuildContext context) => ClassStage(
    children: [
      SqlCommand(
        initialQuery: widget.initialQuery,
        onExecute: (query) => setState(() => _executed = query),
      ),
      FactCard(title: 'SqlCommand', facts: {'onExecute': _executed}),
    ],
  );
}
