// packages/sincewhen_drift_framework/test/src/tables/tag_items/tag_items_dao_test.dart

import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sincewhen_drift_framework/src/database/database.dart';
import 'package:sincewhen_drift_framework/src/tables/tag_items/tag_items_dao.dart';
import 'package:sincewhen_models/sincewhen_models.dart';

void main() {
  group('TagItemsDao', () {
    // Rows the tag links point at. Inserted before every test so each
    // link references an existing record and an existing glossary entry.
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

    late SinceWhenDatabase database;
    late TagItemsDao dao;

    setUp(() async {
      database = SinceWhenDatabase(NativeDatabase.memory());
      dao = database.tagItemsDao;

      await database.sinceWhenItemsDao.insertItem(firstRecord);
      await database.sinceWhenItemsDao.insertItem(secondRecord);
      await database.glossaryItemsDao.insertItem(health);
      await database.glossaryItemsDao.insertItem(work);
    });

    tearDown(() => database.close());

    group('allItems', () {
      test('returns an empty list when the table is empty', () async {
        expect(await dao.allItems(), isEmpty);
      });

      test('returns every tag link', () async {
        final insertedFirstHealth = await dao.insertItem(firstHealth);
        final insertedFirstWork = await dao.insertItem(firstWork);
        final insertedSecondHealth = await dao.insertItem(secondHealth);

        expect(
          await dao.allItems(),
          unorderedEquals([
            insertedFirstHealth,
            insertedFirstWork,
            insertedSecondHealth,
          ]),
        );
      });
    });

    group('watchAllItems', () {
      test('emits the current links and re-emits on change', () async {
        final emissions = StreamIterator(dao.watchAllItems());

        expect(await emissions.moveNext(), isTrue);
        expect(emissions.current, isEmpty);

        final inserted = await dao.insertItem(firstHealth);

        expect(await emissions.moveNext(), isTrue);
        expect(emissions.current, equals([inserted]));

        await emissions.cancel();
      });
    });

    group('itemsForRecord', () {
      test('returns only the links of the given record', () async {
        final insertedFirstHealth = await dao.insertItem(firstHealth);
        final insertedFirstWork = await dao.insertItem(firstWork);
        await dao.insertItem(secondHealth);

        expect(
          await dao.itemsForRecord(firstRecord.createdTimestamp),
          unorderedEquals([insertedFirstHealth, insertedFirstWork]),
        );
      });

      test('returns an empty list when the record has no links', () async {
        await dao.insertItem(firstHealth);

        expect(
          await dao.itemsForRecord(secondRecord.createdTimestamp),
          isEmpty,
        );
      });
    });

    group('watchItemsForRecord', () {
      test('emits the record links and re-emits on change', () async {
        final emissions = StreamIterator(
          dao.watchItemsForRecord(firstRecord.createdTimestamp),
        );

        expect(await emissions.moveNext(), isTrue);
        expect(emissions.current, isEmpty);

        final inserted = await dao.insertItem(firstHealth);

        expect(await emissions.moveNext(), isTrue);
        expect(emissions.current, equals([inserted]));

        await emissions.cancel();
      });
    });

    group('itemsForGlossary', () {
      test('returns only the links of the given glossary entry', () async {
        final insertedFirstHealth = await dao.insertItem(firstHealth);
        await dao.insertItem(firstWork);
        final insertedSecondHealth = await dao.insertItem(secondHealth);

        expect(
          await dao.itemsForGlossary(health.createdTimestamp),
          unorderedEquals([insertedFirstHealth, insertedSecondHealth]),
        );
      });

      test('returns an empty list when the entry has no links', () async {
        await dao.insertItem(firstHealth);

        expect(await dao.itemsForGlossary(work.createdTimestamp), isEmpty);
      });
    });

    group('itemCount', () {
      test('returns zero when the table is empty', () async {
        expect(await dao.itemCount(), equals(0));
      });

      test('returns the number of links', () async {
        await dao.insertItem(firstHealth);
        await dao.insertItem(firstWork);

        expect(await dao.itemCount(), equals(2));
      });
    });

    group('watchItemCount', () {
      test('emits the current count and re-emits on change', () async {
        final emissions = StreamIterator(dao.watchItemCount());

        expect(await emissions.moveNext(), isTrue);
        expect(emissions.current, equals(0));

        await dao.insertItem(firstHealth);

        expect(await emissions.moveNext(), isTrue);
        expect(emissions.current, equals(1));

        await emissions.cancel();
      });
    });

    group('insertItem', () {
      test('returns the persisted row with a database-assigned id', () async {
        final inserted = await dao.insertItem(firstHealth.copyWith(id: 99));

        expect(inserted, equals(firstHealth.copyWith(id: 1)));
        expect(await dao.allItems(), equals([inserted]));
      });

      test('assigns increasing ids', () async {
        final first = await dao.insertItem(firstHealth);
        final second = await dao.insertItem(firstWork);

        expect(first.id, equals(1));
        expect(second.id, equals(2));
      });

      test('rejects a duplicate record and glossary pair', () async {
        await dao.insertItem(firstHealth);

        await expectLater(
          dao.insertItem(firstHealth),
          throwsA(isA<Exception>()),
        );
      });
    });

    group('deleteItem', () {
      test('deletes the matching row and returns true', () async {
        final insertedFirstHealth = await dao.insertItem(firstHealth);
        final insertedFirstWork = await dao.insertItem(firstWork);

        expect(await dao.deleteItem(insertedFirstHealth), isTrue);
        expect(await dao.allItems(), equals([insertedFirstWork]));
      });

      test('returns false when no row matches the id', () async {
        final inserted = await dao.insertItem(firstHealth);

        expect(
          await dao.deleteItem(inserted.copyWith(id: inserted.id + 1)),
          isFalse,
        );
        expect(await dao.allItems(), equals([inserted]));
      });
    });
  });
}
