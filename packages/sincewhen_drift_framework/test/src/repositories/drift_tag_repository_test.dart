// packages/sincewhen_drift_framework/test/src/repositories/drift_tag_repository_test.dart

import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sincewhen_drift_framework/src/database/database.dart';
import 'package:sincewhen_drift_framework/src/repositories/drift_tag_repository.dart';
import 'package:sincewhen_models/sincewhen_models.dart';

void main() {
  group('DriftTagRepository', () {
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
    // Typed as the contract: consumers only ever see `TagRepository`.
    late TagRepository repository;

    setUp(() async {
      database = SinceWhenDatabase(NativeDatabase.memory());
      repository = DriftTagRepository(database.tagItemsDao);

      await database.sinceWhenItemsDao.insertItem(firstRecord);
      await database.sinceWhenItemsDao.insertItem(secondRecord);
      await database.glossaryItemsDao.insertItem(health);
      await database.glossaryItemsDao.insertItem(work);
    });

    tearDown(() => database.close());

    test('allItems returns every tag link', () async {
      final insertedFirstHealth = await repository.insertItem(firstHealth);
      final insertedSecondHealth = await repository.insertItem(secondHealth);

      expect(
        await repository.allItems(),
        unorderedEquals([insertedFirstHealth, insertedSecondHealth]),
      );
    });

    test('watchAllItems emits the links and re-emits on change', () async {
      final emissions = StreamIterator(repository.watchAllItems());

      expect(await emissions.moveNext(), isTrue);
      expect(emissions.current, isEmpty);

      final inserted = await repository.insertItem(firstHealth);

      expect(await emissions.moveNext(), isTrue);
      expect(emissions.current, equals([inserted]));

      await emissions.cancel();
    });

    test('itemsForRecord returns only the links of the record', () async {
      final insertedFirstHealth = await repository.insertItem(firstHealth);
      final insertedFirstWork = await repository.insertItem(firstWork);
      await repository.insertItem(secondHealth);

      expect(
        await repository.itemsForRecord(firstRecord.createdTimestamp),
        unorderedEquals([insertedFirstHealth, insertedFirstWork]),
      );
    });

    test(
      'watchItemsForRecord emits the record links and re-emits on change',
      () async {
        final emissions = StreamIterator(
          repository.watchItemsForRecord(firstRecord.createdTimestamp),
        );

        expect(await emissions.moveNext(), isTrue);
        expect(emissions.current, isEmpty);

        final inserted = await repository.insertItem(firstHealth);

        expect(await emissions.moveNext(), isTrue);
        expect(emissions.current, equals([inserted]));

        await emissions.cancel();
      },
    );

    test('itemsForGlossary returns only the links of the entry', () async {
      final insertedFirstHealth = await repository.insertItem(firstHealth);
      await repository.insertItem(firstWork);
      final insertedSecondHealth = await repository.insertItem(secondHealth);

      expect(
        await repository.itemsForGlossary(health.createdTimestamp),
        unorderedEquals([insertedFirstHealth, insertedSecondHealth]),
      );
    });

    test('itemCount returns the number of links', () async {
      expect(await repository.itemCount(), equals(0));

      await repository.insertItem(firstHealth);
      await repository.insertItem(firstWork);

      expect(await repository.itemCount(), equals(2));
    });

    test('watchItemCount emits the count and re-emits on change', () async {
      final emissions = StreamIterator(repository.watchItemCount());

      expect(await emissions.moveNext(), isTrue);
      expect(emissions.current, equals(0));

      await repository.insertItem(firstHealth);

      expect(await emissions.moveNext(), isTrue);
      expect(emissions.current, equals(1));

      await emissions.cancel();
    });

    test('insertItem returns the persisted row with its id', () async {
      final inserted = await repository.insertItem(firstHealth);

      expect(inserted, equals(firstHealth.copyWith(id: 1)));
      expect(await repository.allItems(), equals([inserted]));
    });

    test('deleteItem deletes the matching row', () async {
      final inserted = await repository.insertItem(firstHealth);

      expect(
        await repository.deleteItem(inserted.copyWith(id: inserted.id + 1)),
        isFalse,
      );
      expect(await repository.deleteItem(inserted), isTrue);
      expect(await repository.allItems(), isEmpty);
    });
  });
}
