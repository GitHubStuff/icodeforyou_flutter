// packages/sincewhen_drift_framework/test/src/tables/tag_items/tag_items_test.dart

import 'package:drift/drift.dart' show Index;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sincewhen_drift_framework/src/database/database.dart';
import 'package:sincewhen_drift_framework/src/tables/tag_items/tag_items.dart';

void main() {
  group('TagItems', () {
    group('declaration', () {
      // The column getters are drift DSL: they exist only for
      // `drift_dev` to read, and the generated table overrides each
      // one. Called on the hand-written class they throw by design.
      late TagItems table;

      setUp(() => table = TagItems());

      test('names the table tags', () {
        expect(table.tableName, equals('tags'));
      });

      test('id is declaration-only', () {
        expect(() => table.id, throwsUnsupportedError);
      });

      test('recordTimestamp is declaration-only', () {
        expect(() => table.recordTimestamp, throwsUnsupportedError);
      });

      test('glossaryTimestamp is declaration-only', () {
        expect(() => table.glossaryTimestamp, throwsUnsupportedError);
      });

      test('uniqueKeys is declaration-only', () {
        expect(() => table.uniqueKeys, throwsUnsupportedError);
      });
    });

    group('generated table', () {
      late SinceWhenDatabase database;

      setUp(() => database = SinceWhenDatabase(NativeDatabase.memory()));

      tearDown(() => database.close());

      test('is named tags', () {
        expect(database.tagItems.actualTableName, equals('tags'));
      });

      test('keeps the declared column names', () {
        expect(
          database.tagItems.$columns.map((column) => column.name),
          unorderedEquals(['id', 'record_timestamp', 'glossary_timestamp']),
        );
      });

      test('uses id as the primary key', () {
        expect(
          database.tagItems.$primaryKey,
          equals({database.tagItems.id}),
        );
      });

      test('is unique across the record and glossary pair', () {
        expect(
          database.tagItems.uniqueKeys,
          equals([
            {
              database.tagItems.recordTimestamp,
              database.tagItems.glossaryTimestamp,
            },
          ]),
        );
      });

      test('declares its glossary index', () {
        expect(
          database.allSchemaEntities.whereType<Index>().map(
            (index) => index.entityName,
          ),
          contains('idx_tags_glossary'),
        );
      });
    });
  });
}
