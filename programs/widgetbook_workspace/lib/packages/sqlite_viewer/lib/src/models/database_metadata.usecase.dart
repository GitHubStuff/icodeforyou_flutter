// programs/widgetbook_workspace/lib/packages/sqlite_viewer/lib/src/models/database_metadata.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:sqlite_viewer/sqlite_viewer.dart' show DatabaseMetadata;
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/sqlite_viewer/class_stage.dart'
    show ClassStage, FactCard;
import 'package:widgetbook_workspace/packages/sqlite_viewer/sample_database.dart'
    show sampleMetadata;

/// [DatabaseMetadata] of a file whose size a knob sets, and of a database
/// in memory.
@widgetbook.UseCase(name: 'Interactive', type: DatabaseMetadata)
Widget buildDatabaseMetadataInteractive(BuildContext context) {
  final size = context.knobs.int.slider(
    label: 'databaseSize',
    initialValue: sampleMetadata.databaseSize,
    max: 10000000,
  );

  return ClassStage(
    children: [
      _MetadataCard(
        title: 'In a file',
        metadata: sampleMetadata.copyWith(databaseSize: size),
      ),
      _MetadataCard(
        title: 'In memory',
        metadata: sampleMetadata.copyWith(
          fullPath: DatabaseMetadata.inMemoryToken,
        ),
      ),
    ],
  );
}

/// The members of some [metadata].
class _MetadataCard extends StatelessWidget {
  const new({required this.title, required this.metadata});

  final String title;
  final DatabaseMetadata metadata;

  @override
  Widget build(BuildContext context) => FactCard(
    title: title,
    facts: {
      'fullPath': metadata.fullPath,
      'filename': metadata.filename,
      'isInMemory': metadata.isInMemory,
      'sqliteVersion': metadata.sqliteVersion,
      'formattedSize': metadata.formattedSize,
      'tableCount': metadata.tableCount,
    },
  );
}
