// programs/widgetbook_workspace/lib/packages/sqlite_viewer/lib/src/failures/sqlite_viewer_failure.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:sqlite_viewer/sqlite_viewer.dart'
    show
        SqliteViewerFailure,
        ViewerDatabaseNotOpen,
        ViewerInvalidQuery,
        ViewerMetadataFailed,
        ViewerPragmaFailed,
        ViewerQueryFailed,
        ViewerTableNotFound,
        ViewerUnexpectedError;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/sqlite_viewer/class_stage.dart'
    show ClassStage, FactCard;

/// Every [SqliteViewerFailure] and the message it shows.
@widgetbook.UseCase(name: 'Gallery', type: SqliteViewerFailure)
Widget buildSqliteViewerFailureGallery(BuildContext context) {
  const query = 'SELECT * FROM missing';
  const error = 'no such table: missing';
  const failures = <String, SqliteViewerFailure>{
    'ViewerDatabaseNotOpen': ViewerDatabaseNotOpen(),
    'ViewerTableNotFound': ViewerTableNotFound('missing'),
    'ViewerInvalidQuery': ViewerInvalidQuery('DROP TABLE users'),
    'ViewerQueryFailed': ViewerQueryFailed(query, error),
    'ViewerPragmaFailed': ViewerPragmaFailed('missing', 'table_info', error),
    'ViewerMetadataFailed': ViewerMetadataFailed('database size', error),
    'ViewerUnexpectedError': ViewerUnexpectedError(error),
  };

  return ClassStage(
    children: [
      for (final MapEntry(key: name, value: failure) in failures.entries)
        FactCard(title: name, facts: {'message': failure.message}),
    ],
  );
}
