// packages/sqlite_viewer/lib/src/cubit/sqlite_viewer_cubit.dart

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:sqlite_viewer/sqlite_viewer.dart'
    show
        DatabaseMetadata,
        MetadataLoadFailed,
        MetadataLoaded,
        MetadataLoading,
        PragmaKey,
        QueryExecuting,
        QueryFailed,
        QueryResultLoaded,
        SqliteViewerAbstract,
        SqliteViewerFailure,
        SqliteViewerState,
        TableDetailLoadFailed,
        TableDetailLoaded,
        TableDetailLoading,
        ViewerConnecting,
        ViewerConnectionFailed,
        ViewerDatabaseNotOpen,
        ViewerDisconnected;
import 'package:sqlite_viewer/src/utils/query_validator.dart'
    show QueryValidator;

/// Cubit for managing sqlite_viewer state.
///
/// Accepts any [SqliteViewerAbstract] implementation as a data source.
/// Handles loading metadata, table details, and executing custom queries.
///
/// Example usage:
/// ```dart
/// final db = await SinceWhenDatabase.openOrCreate();
/// final cubit = SqliteViewerCubit(db);
///
/// // Connect and load metadata
/// await cubit.connect();
///
/// // Select a table to view
/// await cubit.selectTable('users');
///
/// // Execute custom query
/// await cubit.executeQuery('SELECT * FROM users WHERE active = 1');
/// ```
class SqliteViewerCubit extends Cubit<SqliteViewerState> {
  /// Creates a viewer cubit with the given database 'source'.
  SqliteViewerCubit(this._source) : super(const ViewerDisconnected());

  /// Creates a cubit pre-seeded with [initialState] for testing.
  @visibleForTesting
  SqliteViewerCubit.seeded(this._source, SqliteViewerState initialState)
    : super(initialState);

  /// Creates a cubit pre-seeded with [initialState] for use outside tests —
  /// for example in a widgetbook workspace.
  ///
  /// Identical to [SqliteViewerCubit.seeded] but without the
  /// [visibleForTesting] restriction.
  SqliteViewerCubit.withState(this._source, SqliteViewerState initialState)
    : super(initialState);

  final SqliteViewerAbstract _source;

  // ═══════════════════════════════════════════════════════════════════════════
  // Connection
  // ═══════════════════════════════════════════════════════════════════════════

  /// Connects to the database source and loads initial metadata.
  ///
  /// Transitions: [ViewerDisconnected] → [ViewerConnecting] → [MetadataLoaded]
  /// On failure: → [ViewerConnectionFailed]
  Future<void> connect() async {
    _emitIfOpen(const ViewerConnecting());

    final metadataResult = await _loadMetadata();

    metadataResult.match(
      (failure) => _emitIfOpen(ViewerConnectionFailed(failure: failure)),
      (metadata) => _emitIfOpen(MetadataLoaded(metadata: metadata)),
    );
  }

  /// Disconnects from the database source.
  ///
  /// Resets state to [ViewerDisconnected].
  void disconnect() {
    _emitIfOpen(const ViewerDisconnected());
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Metadata
  // ═══════════════════════════════════════════════════════════════════════════

  /// Refreshes database metadata.
  ///
  /// Requires being in a connected state (any state with metadata).
  /// Transitions: [MetadataLoaded] → [MetadataLoading] → [MetadataLoaded]
  /// On failure: → [MetadataLoadFailed]
  Future<void> refreshMetadata() async {
    final currentMetadata = _getCurrentMetadata();
    if (currentMetadata == null) {
      _emitIfOpen(
        const ViewerConnectionFailed(
          failure: ViewerDatabaseNotOpen(),
        ),
      );
      return;
    }

    _emitIfOpen(MetadataLoading(metadata: currentMetadata));

    final metadataResult = await _loadMetadata();

    metadataResult.match(
      (failure) => _emitIfOpen(
        MetadataLoadFailed(
          failure: failure,
          metadata: currentMetadata,
        ),
      ),
      (metadata) => _emitIfOpen(MetadataLoaded(metadata: metadata)),
    );
  }

  /// Returns to metadata view from table detail or query result.
  ///
  /// Requires being in a connected state.
  void showMetadata() {
    final currentMetadata = _getCurrentMetadata();
    if (currentMetadata == null) return;

    _emitIfOpen(MetadataLoaded(metadata: currentMetadata));
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Table Detail
  // ═══════════════════════════════════════════════════════════════════════════

  /// Loads and displays details for a specific table.
  ///
  /// Loads column definitions, indexes, foreign keys, and table data.
  /// Transitions: → [TableDetailLoading] → [TableDetailLoaded]
  /// On failure: → [TableDetailLoadFailed]
  Future<void> selectTable(String tableName) async {
    final currentMetadata = _getCurrentMetadata();
    if (currentMetadata == null) {
      _emitIfOpen(
        const ViewerConnectionFailed(
          failure: ViewerDatabaseNotOpen(),
        ),
      );
      return;
    }

    _emitIfOpen(
      TableDetailLoading(
        metadata: currentMetadata,
        tableName: tableName,
      ),
    );

    // Load column names
    final columnsResult = await _source.getColumnNames(tableName);
    if (isClosed) return;
    if (columnsResult case Left(:final value)) {
      _emitTableDetailFailure(currentMetadata, tableName, value);
      return;
    }
    final columns = columnsResult.getRight().toNullable()!;

    // Load PRAGMA table_info
    final tableInfoResult = await _source.getPragma(
      tableName: tableName,
      key: PragmaKey.tableInfo,
    );
    if (isClosed) return;
    if (tableInfoResult case Left(:final value)) {
      _emitTableDetailFailure(currentMetadata, tableName, value);
      return;
    }
    final tableInfo = tableInfoResult.getRight().toNullable()!;

    // Load PRAGMA index_list
    final indexListResult = await _source.getPragma(
      tableName: tableName,
      key: PragmaKey.indexList,
    );
    if (isClosed) return;
    if (indexListResult case Left(:final value)) {
      _emitTableDetailFailure(currentMetadata, tableName, value);
      return;
    }
    final indexList = indexListResult.getRight().toNullable()!;

    // Load PRAGMA foreign_key_list
    final foreignKeysResult = await _source.getPragma(
      tableName: tableName,
      key: PragmaKey.foreignKeyList,
    );
    if (isClosed) return;
    if (foreignKeysResult case Left(:final value)) {
      _emitTableDetailFailure(currentMetadata, tableName, value);
      return;
    }
    final foreignKeys = foreignKeysResult.getRight().toNullable()!;

    // Load row count
    final rowCountResult = await _source.getRowCount(tableName);
    if (isClosed) return;
    if (rowCountResult case Left(:final value)) {
      _emitTableDetailFailure(currentMetadata, tableName, value);
      return;
    }
    final rowCount = rowCountResult.getRight().toNullable()!;

    // Load table data (SELECT * FROM table)
    final rowsResult = await _source.executeSelect(
      'SELECT * FROM "$tableName"',
    );
    if (isClosed) return;
    if (rowsResult case Left(:final value)) {
      _emitTableDetailFailure(currentMetadata, tableName, value);
      return;
    }
    final rows = rowsResult.getRight().toNullable()!;

    _emitIfOpen(
      TableDetailLoaded(
        metadata: currentMetadata,
        tableName: tableName,
        columns: columns,
        tableInfo: tableInfo,
        indexList: indexList,
        foreignKeys: foreignKeys,
        rows: rows,
        rowCount: rowCount,
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Custom Query
  // ═══════════════════════════════════════════════════════════════════════════

  /// Executes a custom SELECT query.
  ///
  /// Validates that the query is a SELECT or WITH statement.
  /// Transitions: → [QueryExecuting] → [QueryResultLoaded]
  /// On failure: → [QueryFailed]
  Future<void> executeQuery(String sql) async {
    final currentMetadata = _getCurrentMetadata();
    if (currentMetadata == null) {
      _emitIfOpen(
        const ViewerConnectionFailed(
          failure: ViewerDatabaseNotOpen(),
        ),
      );
      return;
    }

    // Validate query before execution — getLeft() avoids unreachable throw arm.
    final validationResult = QueryValidator.validate(sql);
    if (validationResult case Left(:final value)) {
      _emitIfOpen(
        QueryFailed(
          metadata: currentMetadata,
          query: sql,
          failure: value,
        ),
      );
      return;
    }
    final validatedQuery = validationResult.getRight().toNullable()!;

    _emitIfOpen(
      QueryExecuting(
        metadata: currentMetadata,
        query: validatedQuery,
      ),
    );

    final result = await _source.executeSelect(validatedQuery);

    result.match(
      (failure) => _emitIfOpen(
        QueryFailed(
          metadata: currentMetadata,
          query: validatedQuery,
          failure: failure,
        ),
      ),
      (rows) {
        final columns = rows.isNotEmpty ? rows.first.keys.toList() : <String>[];

        _emitIfOpen(
          QueryResultLoaded(
            metadata: currentMetadata,
            query: validatedQuery,
            columns: columns,
            rows: rows,
          ),
        );
      },
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Private Helpers
  // ═══════════════════════════════════════════════════════════════════════════

  void _emitTableDetailFailure(
    DatabaseMetadata metadata,
    String tableName,
    SqliteViewerFailure failure,
  ) {
    _emitIfOpen(
      TableDetailLoadFailed(
        metadata: metadata,
        tableName: tableName,
        failure: failure,
      ),
    );
  }

  Future<Either<SqliteViewerFailure, DatabaseMetadata>> _loadMetadata() async {
    final pathResult = await _source.getFullPath();
    if (pathResult case Left(:final value)) return Left(value);
    final fullPath = pathResult.getRight().toNullable()!;

    final versionResult = await _source.getSqliteVersion();
    if (versionResult case Left(:final value)) return Left(value);
    final sqliteVersion = versionResult.getRight().toNullable()!;

    final sizeResult = await _source.getDatabaseSize();
    if (sizeResult case Left(:final value)) return Left(value);
    final databaseSize = sizeResult.getRight().toNullable()!;

    final tablesResult = await _source.getTableNames();
    if (tablesResult case Left(:final value)) return Left(value);
    final tables = tablesResult.getRight().toNullable()!;

    return Right(
      DatabaseMetadata(
        fullPath: fullPath,
        sqliteVersion: sqliteVersion,
        databaseSize: databaseSize,
        tables: tables,
      ),
    );
  }

  DatabaseMetadata? _getCurrentMetadata() {
    final currentState = state;
    return switch (currentState) {
      ViewerDisconnected() => null,
      ViewerConnecting() => null,
      ViewerConnectionFailed() => null,
      MetadataLoading(:final metadata) => metadata,
      MetadataLoaded(:final metadata) => metadata,
      MetadataLoadFailed(:final metadata) => metadata,
      TableDetailLoading(:final metadata) => metadata,
      TableDetailLoaded(:final metadata) => metadata,
      TableDetailLoadFailed(:final metadata) => metadata,
      QueryExecuting(:final metadata) => metadata,
      QueryResultLoaded(:final metadata) => metadata,
      QueryFailed(:final metadata) => metadata,
    };
  }

  /// Emits [next] only when the cubit is still open.
  void _emitIfOpen(SqliteViewerState next) {
    if (isClosed) return;
    emit(next);
  }
}
