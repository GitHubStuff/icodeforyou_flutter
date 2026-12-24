// packages/sincewhen_drift_framework/test/src/database/database_test.dart

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sincewhen_drift_framework/src/database/database.dart';
import 'package:sincewhen_models/sincewhen_models.dart';

/// Reads SQLite's per-connection foreign key switch: 1 is on, 0 is off.
Future<int> _foreignKeysPragma(SinceWhenDatabase database) async {
  final row = await database.customSelect('PRAGMA foreign_keys').getSingle();
  return row.read<int>('foreign_keys');
}

void main() {
  group('SinceWhenDatabase', () {
    const firstRecord = SinceWhenItem(
      id: 0,
      createdTimestamp: 1672531200000001,
      reviewedTimestamp: 1672531200000011,
      editedTimestamp: 1672531200000021,
      sequenceNumber: 0,
      content: 'First record',
    );
    const secondRecord = SinceWhenItem(
      id: 0,
      createdTimestamp: 1672531200000002,
      reviewedTimestamp: 1672531200000012,
      editedTimestamp: 1672531200000022,
      sequenceNumber: 0,
      content: 'Second record',
    );
    const health = GlossaryItem(
      id: 0,
      createdTimestamp: 1672531200000101,
      tag: 'Health',
      colorArgb: 0xFFE53935,
      descr: 'For health data',
    );
    const work = GlossaryItem(
      id: 0,
      createdTimestamp: 1672531200000102,
      tag: 'Work',
      colorArgb: 0xFF1E88E5,
      descr: 'For work data',
    );

    /// A timestamp no record or glossary entry uses.
    const missingTimestamp = 1672531200009999;

    // The `id` passed to an insert is ignored: the database assigns it.
    final firstHealth = TagItem(
      id: 0,
      recordTimestamp: firstRecord.createdTimestamp,
      glossaryTimestamp: health.createdTimestamp,
    );
    final firstWork = TagItem(
      id: 0,
      recordTimestamp: firstRecord.createdTimestamp,
      glossaryTimestamp: work.createdTimestamp,
    );
    final secondHealth = TagItem(
      id: 0,
      recordTimestamp: secondRecord.createdTimestamp,
      glossaryTimestamp: health.createdTimestamp,
    );

    group('in memory', () {
      late SinceWhenDatabase database;

      setUp(() => database = SinceWhenDatabase(NativeDatabase.memory()));

      tearDown(() => database.close());

      test('is at schema version 1', () {
        expect(database.schemaVersion, equals(1));
      });

      test('creates every table on first open', () async {
        expect(await database.sinceWhenItemsDao.itemCount(), equals(0));
        expect(await database.glossaryItemsDao.itemCount(), equals(0));
        expect(await database.tagItemsDao.itemCount(), equals(0));
      });

      // Regression: nothing used to run `PRAGMA foreign_keys = ON`, so the
      // `REFERENCES ... ON DELETE CASCADE` clauses on the tags table were
      // never acted on and deleting a parent row left orphan tag links.
      group('foreign keys', () {
        test('are enforced', () async {
          expect(await _foreignKeysPragma(database), equals(1));
        });

        group('with tag links in place', () {
          late SinceWhenItem insertedFirstRecord;
          late GlossaryItem insertedHealth;
          late TagItem insertedFirstHealth;
          late TagItem insertedFirstWork;
          late TagItem insertedSecondHealth;

          setUp(() async {
            insertedFirstRecord = await database.sinceWhenItemsDao.insertItem(
              firstRecord,
            );
            await database.sinceWhenItemsDao.insertItem(secondRecord);
            insertedHealth = await database.glossaryItemsDao.insertItem(
              health,
            );
            await database.glossaryItemsDao.insertItem(work);

            final tags = database.tagItemsDao;
            insertedFirstHealth = await tags.insertItem(firstHealth);
            insertedFirstWork = await tags.insertItem(firstWork);
            insertedSecondHealth = await tags.insertItem(secondHealth);
          });

          test('deleting a record deletes only its tag links', () async {
            expect(
              await database.sinceWhenItemsDao.deleteItem(insertedFirstRecord),
              isTrue,
            );

            expect(
              await database.tagItemsDao.allItems(),
              equals([insertedSecondHealth]),
            );
          });

          test(
            'deleting a glossary entry deletes only its tag links',
            () async {
              expect(
                await database.glossaryItemsDao.deleteItem(insertedHealth),
                isTrue,
              );

              expect(
                await database.tagItemsDao.allItems(),
                equals([insertedFirstWork]),
              );
            },
          );

          test('deleting a tag link leaves its record and entry', () async {
            expect(
              await database.tagItemsDao.deleteItem(insertedFirstHealth),
              isTrue,
            );

            expect(await database.sinceWhenItemsDao.itemCount(), equals(2));
            expect(await database.glossaryItemsDao.itemCount(), equals(2));
          });
        });

        group('with no parent row', () {
          setUp(() async {
            await database.sinceWhenItemsDao.insertItem(firstRecord);
            await database.glossaryItemsDao.insertItem(health);
          });

          test('rejects a tag link to a missing record', () async {
            await expectLater(
              database.tagItemsDao.insertItem(
                firstHealth.copyWith(recordTimestamp: missingTimestamp),
              ),
              throwsA(isA<Exception>()),
            );
            expect(await database.tagItemsDao.itemCount(), equals(0));
          });

          test('rejects a tag link to a missing glossary entry', () async {
            await expectLater(
              database.tagItemsDao.insertItem(
                firstHealth.copyWith(glossaryTimestamp: missingTimestamp),
              ),
              throwsA(isA<Exception>()),
            );
            expect(await database.tagItemsDao.itemCount(), equals(0));
          });
        });
      });
    });

    group('in a file', () {
      late Directory folder;
      late File file;

      setUp(() {
        folder = Directory.systemTemp.createTempSync('sincewhen_database_');
        file = File(p.join(folder.path, 'since_when_test.sqlite'));
      });

      tearDown(() => folder.deleteSync(recursive: true));

      // The setting is per connection and is not stored in the file, so it
      // must be applied on every open, not only when the schema is created.
      test('enforces foreign keys again after a reopen', () async {
        final first = SinceWhenDatabase(NativeDatabase(file));
        expect(await _foreignKeysPragma(first), equals(1));
        await first.close();

        final second = SinceWhenDatabase(NativeDatabase(file));
        addTearDown(second.close);

        expect(await _foreignKeysPragma(second), equals(1));
      });

      test('cascades a delete made after a reopen', () async {
        final first = SinceWhenDatabase(NativeDatabase(file));
        final insertedRecord = await first.sinceWhenItemsDao.insertItem(
          firstRecord,
        );
        await first.glossaryItemsDao.insertItem(health);
        await first.tagItemsDao.insertItem(firstHealth);
        await first.close();

        final second = SinceWhenDatabase(NativeDatabase(file));
        addTearDown(second.close);

        expect(await second.tagItemsDao.itemCount(), equals(1));
        expect(
          await second.sinceWhenItemsDao.deleteItem(insertedRecord),
          isTrue,
        );
        expect(await second.tagItemsDao.itemCount(), equals(0));
      });
    });
  });
}
