// programs/widgetbook_workspace/lib/packages/sqlite_viewer/lib/src/abstract/sqlite_viewer_abstract.usecase.dart

import 'package:fpdart/fpdart.dart' show Either;
import 'package:material_ui/material_ui.dart';
import 'package:sqlite_viewer/sqlite_viewer.dart'
    show
        PragmaKey,
        SqliteViewerAbstract,
        SqliteViewerFailure,
        ViewerDatabaseNotOpen;
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/sqlite_viewer/class_stage.dart'
    show ClassStage, FactCard;
import 'package:widgetbook_workspace/packages/sqlite_viewer/sample_database.dart'
    show SampleDatabase, SampleRow, sampleTable;

/// What a [SqliteViewerAbstract] answers, call by call.
///
/// Turn the knob off to see how it reports a failure instead of throwing.
@widgetbook.UseCase(name: 'Sample Database', type: SqliteViewerAbstract)
Widget buildSqliteViewerAbstractSampleDatabase(BuildContext context) {
  final isOpen = context.knobs.boolean(
    label: 'Database is open',
    initialValue: true,
  );

  return _AnswersView(
    key: ValueKey(isOpen),
    title: 'SqliteViewerAbstract',
    ask: () => _askEverything(
      SampleDatabase(failure: isOpen ? null : const ViewerDatabaseNotOpen()),
    ),
  );
}

/// What each [PragmaKey] tells about a table.
@widgetbook.UseCase(name: 'Values', type: PragmaKey)
Widget buildPragmaKeyValues(BuildContext context) =>
    const _AnswersView(title: 'PragmaKey', ask: _askPragmas);

Future<Map<String, Object?>> _askEverything(
  SqliteViewerAbstract database,
) async => {
  'getFullPath': _describe(await database.getFullPath()),
  'getSqliteVersion': _describe(await database.getSqliteVersion()),
  'getDatabaseSize': _describe(await database.getDatabaseSize()),
  'getTableNames': _describe(await database.getTableNames()),
  'getRowCount': _describe(await database.getRowCount(sampleTable)),
  'getColumnNames': _describe(await database.getColumnNames(sampleTable)),
  'executeSelect': _describe(
    (await database.executeSelect('SELECT 1')).map(_countRows),
  ),
};

Future<Map<String, Object?>> _askPragmas() async {
  const database = SampleDatabase();

  return {
    for (final key in PragmaKey.values)
      key.name: _describe(
        await database.getPragma(tableName: sampleTable, key: key),
      ),
  };
}

String _countRows(List<SampleRow> rows) => '${rows.length} rows';

String _describe<T>(Either<SqliteViewerFailure, T> answer) => answer.match(
  (failure) => 'failure: ${failure.message}',
  (value) => '$value',
);

/// Asks once, then shows the answers.
class _AnswersView extends StatefulWidget {
  const new({required this.title, required this.ask, super.key});

  final String title;
  final Future<Map<String, Object?>> Function() ask;

  @override
  State<_AnswersView> createState() => _AnswersViewState();
}

class _AnswersViewState extends State<_AnswersView> {
  late final Future<Map<String, Object?>> _answers = widget.ask();

  @override
  Widget build(BuildContext context) => ClassStage(
    children: [
      FutureBuilder<Map<String, Object?>>(
        future: _answers,
        builder: (context, snapshot) =>
            FactCard(title: widget.title, facts: snapshot.data ?? const {}),
      ),
    ],
  );
}
