// packages/sincewhen_drift_framework/test/src/tables/sincewhen_items/sincewhen_items_test.dart

import 'package:drift/drift.dart' show Index;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sincewhen_drift_framework/src/database/database.dart';
import 'package:sincewhen_drift_framework/src/tables/sincewhen_items/sincewhen_items.dart';

void main() {
  group('SinceWhenItems', () {
    group('declaration', () {
      // The column getters are drift DSL: they exist only for
      // `drift_dev` to read, and the generated table overrides each
      // one. Called on the hand-written class they throw by design.
      late SinceWhenItems table;

      setUp(() => table = SinceWhenItems());

      test('names the table sinceWhen', () {
        expect(table.tableName, equals('sinceWhen'));
      });

      test('id is declaration-only', () {
        expect(() => table.id, throwsUnsupportedError);
      });

      test('createdTimestamp is declaration-only', () {
        expect(() => table.createdTimestamp, throwsUnsupportedError);
      });

      test('reviewedTimestamp is declaration-only', () {
        expect(() => table.reviewedTimestamp, throwsUnsupportedError);
      });

      test('editedTimestamp is declaration-only', () {
        expect(() => table.editedTimestamp, throwsUnsupportedError);
      });

      test('parentTimestamp is declaration-only', () {
        expect(() => table.parentTimestamp, throwsUnsupportedError);
      });

      test('eventTimestamp is declaration-only', () {
        expect(() => table.eventTimestamp, throwsUnsupportedError);
      });

      test('sequenceNumber is declaration-only', () {
        expect(() => table.sequenceNumber, throwsUnsupportedError);
      });

      test('metaData is declaration-only', () {
        expect(() => table.metaData, throwsUnsupportedError);
      });

      test('tldr is declaration-only', () {
        expect(() => table.tldr, throwsUnsupportedError);
      });

      test('content is declaration-only', () {
        expect(() => table.content, throwsUnsupportedError);
      });
    });

    group('generated table', () {
      late SinceWhenDatabase database;

      setUp(() => database = SinceWhenDatabase(NativeDatabase.memory()));

      tearDown(() => database.close());

      test('is named sinceWhen', () {
        expect(database.sinceWhenItems.actualTableName, equals('sinceWhen'));
      });

      test('keeps the declared column names', () {
        expect(
          database.sinceWhenItems.$columns.map((column) => column.name),
          unorderedEquals([
            'id',
            'createdTimestamp',
            'reviewedTimestamp',
            'editedTimestamp',
            'parentTimestamp',
            'eventTimestamp',
            'sequenceNumber',
            'metaData',
            'tldr',
            'content',
          ]),
        );
      });

      test('uses id as the primary key', () {
        expect(
          database.sinceWhenItems.$primaryKey,
          equals({database.sinceWhenItems.id}),
        );
      });

      test('declares its four timestamp indexes', () {
        expect(
          database.allSchemaEntities.whereType<Index>().map(
            (index) => index.entityName,
          ),
          containsAll([
            'idx_since_when_parent',
            'idx_since_when_event',
            'idx_since_when_edited',
            'idx_since_when_reviewed',
          ]),
        );
      });
    });
  });
}
