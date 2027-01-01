// programs/widgetbook_workspace/lib/packages/sqlite_viewer/sample_database.dart

import 'package:fpdart/fpdart.dart' show Either, Left, Right;
import 'package:sqlite_viewer/sqlite_viewer.dart'
    show
        DatabaseMetadata,
        PragmaKey,
        SqliteViewerAbstract,
        SqliteViewerFailure,
        ViewerTableNotFound;

/// A row of a table, or of the answer to a query.
typedef SampleRow = Map<String, Object?>;

/// The one table of the sample database.
const String sampleTable = 'users';

/// The columns of [sampleTable].
const List<String> sampleColumns = ['id', 'name', 'email'];

/// The rows of [sampleTable].
const List<SampleRow> sampleRows = [
  {'id': 1, 'name': 'Alex Reyes', 'email': 'alex@example.com'},
  {'id': 2, 'name': 'Priya Sharma', 'email': 'priya@example.com'},
  {'id': 3, 'name': null, 'email': 'sam@example.com'},
];

/// What `PRAGMA table_info` answers for [sampleTable].
const List<SampleRow> sampleTableInfo = [
  {
    'cid': 0,
    'name': 'id',
    'type': 'INTEGER',
    'notnull': 1,
    'dflt_value': null,
    'pk': 1,
  },
  {
    'cid': 1,
    'name': 'name',
    'type': 'TEXT',
    'notnull': 0,
    'dflt_value': null,
    'pk': 0,
  },
  {
    'cid': 2,
    'name': 'email',
    'type': 'TEXT',
    'notnull': 1,
    'dflt_value': null,
    'pk': 0,
  },
];

/// What `PRAGMA index_list` answers for [sampleTable].
const List<SampleRow> sampleIndexList = [
  {'seq': 0, 'name': 'idx_email', 'unique': 1, 'origin': 'c', 'partial': 0},
];

/// The sample database as a whole.
const DatabaseMetadata sampleMetadata = DatabaseMetadata(
  fullPath: '/data/sample.sqlite',
  sqliteVersion: '3.45.0',
  databaseSize: 81920,
  tables: [sampleTable],
);

/// A [SqliteViewerAbstract] that answers from the sample constants, or only
/// with [failure] when that is given.
final class SampleDatabase implements SqliteViewerAbstract {
  /// Creates a database that works, unless there is a [failure].
  const new({this.failure});

  /// The answer to every call, if any.
  final SqliteViewerFailure? failure;

  Either<SqliteViewerFailure, T> _answer<T>(T value) => switch (failure) {
    null => Right(value),
    final failure => Left(failure),
  };

  Either<SqliteViewerFailure, T> _answerFor<T>(String tableName, T value) =>
      tableName == sampleTable
      ? _answer(value)
      : Left(ViewerTableNotFound(tableName));

  @override
  Future<Either<SqliteViewerFailure, String>> getFullPath() async =>
      _answer(sampleMetadata.fullPath);

  @override
  Future<Either<SqliteViewerFailure, String>> getSqliteVersion() async =>
      _answer(sampleMetadata.sqliteVersion);

  @override
  Future<Either<SqliteViewerFailure, int>> getDatabaseSize() async =>
      _answer(sampleMetadata.databaseSize);

  @override
  Future<Either<SqliteViewerFailure, List<String>>> getTableNames() async =>
      _answer(sampleMetadata.tables);

  @override
  Future<Either<SqliteViewerFailure, int>> getRowCount(
    String tableName,
  ) async => _answerFor(tableName, sampleRows.length);

  @override
  Future<Either<SqliteViewerFailure, List<String>>> getColumnNames(
    String tableName,
  ) async => _answerFor(tableName, sampleColumns);

  @override
  Future<Either<SqliteViewerFailure, List<SampleRow>>> getPragma({
    required String tableName,
    required PragmaKey key,
  }) async => _answerFor(tableName, switch (key) {
    PragmaKey.tableInfo => sampleTableInfo,
    PragmaKey.indexList => sampleIndexList,
    PragmaKey.foreignKeyList => const <SampleRow>[],
  });

  /// Answers every query with all of [sampleRows].
  @override
  Future<Either<SqliteViewerFailure, List<SampleRow>>> executeSelect(
    String sql,
  ) async => _answer(sampleRows);
}
