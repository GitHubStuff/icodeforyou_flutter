// programs/widgetbook_workspace/lib/packages/sqlite_viewer/lib/src/widgets/sqlite_viewer_metadata_panel/sqlite_viewer_metadata_panel.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:sqlite_viewer/sqlite_viewer.dart'
    show SqliteViewerMetadataPanel;
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/sqlite_viewer/sample_database.dart'
    show sampleMetadata;

/// [SqliteViewerMetadataPanel], whose tables can be selected.
@widgetbook.UseCase(name: 'Interactive', type: SqliteViewerMetadataPanel)
Widget buildSqliteViewerMetadataPanelInteractive(BuildContext context) =>
    _PanelDemo(
      isLoading: context.knobs.boolean(label: 'isLoading'),
      canRefresh: context.knobs.boolean(
        label: 'Has a refresh button',
        initialValue: true,
      ),
    );

class _PanelDemo extends StatefulWidget {
  const new({required this.isLoading, required this.canRefresh});

  final bool isLoading;
  final bool canRefresh;

  @override
  State<_PanelDemo> createState() => _PanelDemoState();
}

class _PanelDemoState extends State<_PanelDemo> {
  String? _selectedTable;

  @override
  Widget build(BuildContext context) => Material(
    child: SqliteViewerMetadataPanel(
      metadata: sampleMetadata.copyWith(tables: ['users', 'posts', 'comments']),
      selectedTable: _selectedTable,
      onTableSelected: (table) => setState(() => _selectedTable = table),
      onRefresh: widget.canRefresh ? () {} : null,
      isLoading: widget.isLoading,
    ),
  );
}
