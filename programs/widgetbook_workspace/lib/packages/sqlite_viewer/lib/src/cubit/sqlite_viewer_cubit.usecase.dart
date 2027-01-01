// programs/widgetbook_workspace/lib/packages/sqlite_viewer/lib/src/cubit/sqlite_viewer_cubit.usecase.dart

import 'package:flutter_bloc/flutter_bloc.dart'
    show BlocBuilder, BlocProvider, ReadContext;
import 'package:material_ui/material_ui.dart';
import 'package:sqlite_viewer/sqlite_viewer.dart'
    show
        MetadataLoadFailed,
        MetadataLoaded,
        MetadataLoading,
        QueryExecuting,
        QueryFailed,
        QueryResultLoaded,
        SqliteViewerCubit,
        SqliteViewerState,
        TableDetailLoadFailed,
        TableDetailLoaded,
        TableDetailLoading,
        ViewerConnecting,
        ViewerConnectionFailed,
        ViewerDatabaseNotOpen,
        ViewerDisconnected,
        ViewerInvalidQuery,
        ViewerTableNotFound;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/sqlite_viewer/class_stage.dart'
    show ClassStage, FactCard;
import 'package:widgetbook_workspace/packages/sqlite_viewer/sample_database.dart'
    show
        SampleDatabase,
        sampleColumns,
        sampleIndexList,
        sampleMetadata,
        sampleRows,
        sampleTable,
        sampleTableInfo;

const String _query = 'SELECT * FROM $sampleTable';

/// [SqliteViewerCubit] without its page: a button for every call it has,
/// above the state it leads to.
@widgetbook.UseCase(name: 'Interactive', type: SqliteViewerCubit)
Widget buildSqliteViewerCubitInteractive(BuildContext context) =>
    BlocProvider<SqliteViewerCubit>(
      create: (_) => SqliteViewerCubit(const SampleDatabase()),
      child: BlocBuilder<SqliteViewerCubit, SqliteViewerState>(
        builder: (context, state) => ClassStage(
          children: [
            _CubitButtons(context.read<SqliteViewerCubit>()),
            _StateCard(state),
          ],
        ),
      ),
    );

/// Every [SqliteViewerState].
@widgetbook.UseCase(name: 'Gallery', type: SqliteViewerState)
Widget buildSqliteViewerStateGallery(BuildContext context) {
  const states = <SqliteViewerState>[
    ViewerDisconnected(),
    ViewerConnecting(),
    ViewerConnectionFailed(failure: ViewerDatabaseNotOpen()),
    MetadataLoading(metadata: sampleMetadata),
    MetadataLoaded(metadata: sampleMetadata),
    MetadataLoadFailed(failure: ViewerDatabaseNotOpen()),
    TableDetailLoading(metadata: sampleMetadata, tableName: sampleTable),
    TableDetailLoaded(
      metadata: sampleMetadata,
      tableName: sampleTable,
      columns: sampleColumns,
      tableInfo: sampleTableInfo,
      indexList: sampleIndexList,
      foreignKeys: [],
      rows: sampleRows,
      rowCount: 3,
    ),
    TableDetailLoadFailed(
      metadata: sampleMetadata,
      tableName: 'missing',
      failure: ViewerTableNotFound('missing'),
    ),
    QueryExecuting(metadata: sampleMetadata, query: _query),
    QueryResultLoaded(
      metadata: sampleMetadata,
      query: _query,
      columns: sampleColumns,
      rows: sampleRows,
    ),
    QueryFailed(
      metadata: sampleMetadata,
      query: 'DROP TABLE users',
      failure: ViewerInvalidQuery('DROP TABLE users'),
    ),
  ];

  return ClassStage(children: [for (final state in states) _StateCard(state)]);
}

class _CubitButtons extends StatelessWidget {
  const new(this.cubit);

  final SqliteViewerCubit cubit;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 8,
    runSpacing: 8,
    children: [
      FilledButton(onPressed: cubit.connect, child: const Text('connect')),
      FilledButton.tonal(
        onPressed: cubit.refreshMetadata,
        child: const Text('refreshMetadata'),
      ),
      FilledButton.tonal(
        onPressed: cubit.showMetadata,
        child: const Text('showMetadata'),
      ),
      OutlinedButton(
        onPressed: () => cubit.selectTable(sampleTable),
        child: const Text('selectTable'),
      ),
      OutlinedButton(
        onPressed: () => cubit.selectTable('missing'),
        child: const Text('selectTable (missing)'),
      ),
      OutlinedButton(
        onPressed: () => cubit.executeQuery(_query),
        child: const Text('executeQuery'),
      ),
      OutlinedButton(
        onPressed: () => cubit.executeQuery('DROP TABLE users'),
        child: const Text('executeQuery (refused)'),
      ),
      FilledButton(
        onPressed: cubit.disconnect,
        child: const Text('disconnect'),
      ),
    ],
  );
}

/// The members of a [state] that set it apart from the others.
class _StateCard extends StatelessWidget {
  const new(this.state);

  final SqliteViewerState state;

  @override
  Widget build(BuildContext context) {
    final (title, facts) = _describe(state);
    return FactCard(title: title, facts: facts);
  }

  static (String, Map<String, Object?>) _describe(SqliteViewerState state) =>
      switch (state) {
        ViewerDisconnected() => ('ViewerDisconnected', const {}),
        ViewerConnecting() => ('ViewerConnecting', const {}),
        ViewerConnectionFailed(:final failure) => (
          'ViewerConnectionFailed',
          {'failure': failure.message},
        ),
        MetadataLoading(:final metadata) => (
          'MetadataLoading',
          {'metadata': metadata.filename},
        ),
        MetadataLoaded(:final metadata) => (
          'MetadataLoaded',
          {'metadata': metadata.filename},
        ),
        MetadataLoadFailed(:final failure) => (
          'MetadataLoadFailed',
          {'failure': failure.message},
        ),
        TableDetailLoading(:final tableName) => (
          'TableDetailLoading',
          {'tableName': tableName},
        ),
        TableDetailLoaded(:final tableName, :final columns, :final rowCount) =>
          (
            'TableDetailLoaded',
            {
              'tableName': tableName,
              'columns': columns.join(', '),
              'rowCount': rowCount,
            },
          ),
        TableDetailLoadFailed(:final tableName, :final failure) => (
          'TableDetailLoadFailed',
          {'tableName': tableName, 'failure': failure.message},
        ),
        QueryExecuting(:final query) => ('QueryExecuting', {'query': query}),
        QueryResultLoaded(:final query, :final rowCount) => (
          'QueryResultLoaded',
          {'query': query, 'rowCount': rowCount},
        ),
        QueryFailed(:final query, :final failure) => (
          'QueryFailed',
          {'query': query, 'failure': failure.message},
        ),
      };
}
