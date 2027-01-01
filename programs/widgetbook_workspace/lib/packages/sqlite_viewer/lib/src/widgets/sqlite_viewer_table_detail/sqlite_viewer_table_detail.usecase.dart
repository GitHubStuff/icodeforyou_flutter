// programs/widgetbook_workspace/lib/packages/sqlite_viewer/lib/src/widgets/sqlite_viewer_table_detail/sqlite_viewer_table_detail.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:sqlite_viewer/sqlite_viewer.dart' show SqliteViewerTableDetail;
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/sqlite_viewer/sample_database.dart'
    show
        sampleColumns,
        sampleIndexList,
        sampleRows,
        sampleTable,
        sampleTableInfo;

/// [SqliteViewerTableDetail], with the rows and the schema of a table on
/// two tabs.
@widgetbook.UseCase(name: 'Interactive', type: SqliteViewerTableDetail)
Widget buildSqliteViewerTableDetailInteractive(BuildContext context) {
  final rows = context.knobs.boolean(label: 'Has rows', initialValue: true)
      ? sampleRows
      : const <Map<String, Object?>>[];

  return Material(
    child: SqliteViewerTableDetail(
      tableName: sampleTable,
      columns: sampleColumns,
      tableInfo: sampleTableInfo,
      indexList: sampleIndexList,
      foreignKeys: const [
        {
          'id': 0,
          'seq': 0,
          'table': 'accounts',
          'from': 'id',
          'to': 'user_id',
          'on_update': 'NO ACTION',
          'on_delete': 'CASCADE',
          'match': 'NONE',
        },
      ],
      rows: rows,
      rowCount: rows.length,
      showRowNumbers: context.knobs.boolean(
        label: 'showRowNumbers',
        initialValue: true,
      ),
      isLoading: context.knobs.boolean(label: 'isLoading'),
      onRefresh: () {},
    ),
  );
}
