// packages/sincewhen_drift_framework/lib/src/database/database.dart

import 'package:drift/drift.dart';
import 'package:sincewhen_drift_framework/src/tables/glossary_items/glossary_items.dart'
    show GlossaryItems;
import 'package:sincewhen_drift_framework/src/tables/glossary_items/glossary_items_dao.dart'
    show GlossaryItemsDao;
import 'package:sincewhen_drift_framework/src/tables/sincewhen_items/sincewhen_items.dart'
    show SinceWhenItems;
import 'package:sincewhen_drift_framework/src/tables/sincewhen_items/sincewhen_items_dao.dart'
    show SinceWhenItemsDao;
import 'package:sincewhen_drift_framework/src/tables/tag_items/tag_items.dart'
    show TagItems;
import 'package:sincewhen_drift_framework/src/tables/tag_items/tag_items_dao.dart'
    show TagItemsDao;
// Row classes referenced by the generated part (`@UseRowClass`).
import 'package:sincewhen_models/sincewhen_models.dart'
    show GlossaryItem, SinceWhenItem, TagItem;

// NOTE  To generate '% dart run build_runner build'
part 'database.g.dart';

/// The SinceWhen application database.
///
/// Construct via `SinceWhenDatabaseOpening` and register the instance
/// with `GetIt` at the composition root (see `SinceWhenStartup`);
/// consumers resolve it from there. There is deliberately no global
/// instance in this library.
///
/// Foreign keys are enforced on every connection (see [migration]), so a
/// tag link can only point at an existing record and glossary entry, and
/// deleting either one deletes its tag links with it.
@DriftDatabase(
  tables: [GlossaryItems, SinceWhenItems, TagItems],
  daos: [GlossaryItemsDao, SinceWhenItemsDao, TagItemsDao],
)
class SinceWhenDatabase extends _$SinceWhenDatabase {
  /// Creates the database over [executor].
  SinceWhenDatabase(QueryExecutor executor) : super(executor);

  /// Turns on foreign key enforcement for the current connection.
  ///
  /// SQLite leaves it off by default and does not store the setting in
  /// the database file, so it has to be issued each time a connection is
  /// opened.
  static const String _enableForeignKeys = 'PRAGMA foreign_keys = ON';

  /// Schema version 1. Bump this and add an `onUpgrade` step to
  /// [migration] when the schema changes after first release.
  @override
  int get schemaVersion => 1;

  /// Creates the schema on first open and enforces foreign keys on every
  /// open.
  ///
  /// Without the `beforeOpen` step the `REFERENCES ... ON DELETE CASCADE`
  /// clauses on `TagItems` are parsed but never acted on. It lives here
  /// rather than in an executor so it applies however the database is
  /// opened: in memory, in a file, or in a test.
  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (_) => customStatement(_enableForeignKeys),
  );
}
