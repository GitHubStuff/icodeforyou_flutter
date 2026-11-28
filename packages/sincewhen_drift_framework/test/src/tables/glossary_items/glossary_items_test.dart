// packages/sincewhen_drift_framework/test/src/tables/glossary_items/glossary_items_test.dart

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sincewhen_drift_framework/src/database/database.dart';
import 'package:sincewhen_drift_framework/src/tables/glossary_items/glossary_items.dart';

void main() {
  group('GlossaryItems', () {
    group('declaration', () {
      // The column getters are drift DSL: they exist only for
      // `drift_dev` to read, and the generated table overrides each
      // one. Called on the hand-written class they throw by design.
      late GlossaryItems table;

      setUp(() => table = GlossaryItems());

      test('names the table glossary', () {
        expect(table.tableName, equals('glossary'));
      });

      test('id is declaration-only', () {
        expect(() => table.id, throwsUnsupportedError);
      });

      test('createdTimestamp is declaration-only', () {
        expect(() => table.createdTimestamp, throwsUnsupportedError);
      });

      test('tag is declaration-only', () {
        expect(() => table.tag, throwsUnsupportedError);
      });

      test('colorArgb is declaration-only', () {
        expect(() => table.colorArgb, throwsUnsupportedError);
      });

      test('descr is declaration-only', () {
        expect(() => table.descr, throwsUnsupportedError);
      });
    });

    group('generated table', () {
      late SinceWhenDatabase database;

      setUp(() => database = SinceWhenDatabase(NativeDatabase.memory()));

      tearDown(() => database.close());

      test('is named glossary', () {
        expect(database.glossaryItems.actualTableName, equals('glossary'));
      });

      test('keeps the declared column names', () {
        expect(
          database.glossaryItems.$columns.map((column) => column.name),
          unorderedEquals([
            'id',
            'createdTimestamp',
            'tag',
            'colorArgb',
            'descr',
          ]),
        );
      });

      test('uses id as the primary key', () {
        expect(
          database.glossaryItems.$primaryKey,
          equals({database.glossaryItems.id}),
        );
      });
    });
  });
}
