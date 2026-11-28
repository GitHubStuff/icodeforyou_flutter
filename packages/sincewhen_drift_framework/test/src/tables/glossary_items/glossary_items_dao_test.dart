// packages/sincewhen_drift_framework/test/src/tables/glossary_items/glossary_items_dao_test.dart

import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sincewhen_drift_framework/src/database/database.dart';
import 'package:sincewhen_drift_framework/src/tables/glossary_items/glossary_items_dao.dart';
import 'package:sincewhen_models/sincewhen_models.dart';

void main() {
  group('GlossaryItemsDao', () {
    // The `id` passed to an insert is ignored: the database assigns it.
    const health = GlossaryItem(
      id: 0,
      createdTimestamp: 1672531200000001,
      tag: 'Health',
      colorArgb: 0xFFE53935,
      descr: 'For health data',
    );
    const work = GlossaryItem(
      id: 0,
      createdTimestamp: 1672531200000002,
      tag: 'Work',
      colorArgb: 0xFF1E88E5,
      descr: 'For work data',
    );

    late SinceWhenDatabase database;
    late GlossaryItemsDao dao;

    setUp(() {
      database = SinceWhenDatabase(NativeDatabase.memory());
      dao = database.glossaryItemsDao;
    });

    tearDown(() => database.close());

    group('allItems', () {
      test('returns an empty list when the table is empty', () async {
        expect(await dao.allItems(), isEmpty);
      });

      test('returns every item ordered by tag', () async {
        final insertedWork = await dao.insertItem(work);
        final insertedHealth = await dao.insertItem(health);

        expect(await dao.allItems(), equals([insertedHealth, insertedWork]));
      });
    });

    group('watchAllItems', () {
      test('emits the current items and re-emits on change', () async {
        final emissions = StreamIterator(dao.watchAllItems());

        expect(await emissions.moveNext(), isTrue);
        expect(emissions.current, isEmpty);

        final inserted = await dao.insertItem(health);

        expect(await emissions.moveNext(), isTrue);
        expect(emissions.current, equals([inserted]));

        await emissions.cancel();
      });
    });

    group('allColorArgbValues', () {
      test('returns an empty set when the table is empty', () async {
        expect(await dao.allColorArgbValues(), isEmpty);
      });

      test('returns the color of every item', () async {
        await dao.insertItem(health);
        await dao.insertItem(work);

        expect(
          await dao.allColorArgbValues(),
          equals({health.colorArgb, work.colorArgb}),
        );
      });
    });

    group('itemCount', () {
      test('returns zero when the table is empty', () async {
        expect(await dao.itemCount(), equals(0));
      });

      test('returns the number of items', () async {
        await dao.insertItem(health);
        await dao.insertItem(work);

        expect(await dao.itemCount(), equals(2));
      });
    });

    group('watchItemCount', () {
      test('emits the current count and re-emits on change', () async {
        final emissions = StreamIterator(dao.watchItemCount());

        expect(await emissions.moveNext(), isTrue);
        expect(emissions.current, equals(0));

        await dao.insertItem(health);

        expect(await emissions.moveNext(), isTrue);
        expect(emissions.current, equals(1));

        await emissions.cancel();
      });
    });

    group('itemByTag', () {
      test('returns the item with the given tag', () async {
        await dao.insertItem(health);
        final insertedWork = await dao.insertItem(work);

        expect(await dao.itemByTag(work.tag), equals(insertedWork));
      });

      test('returns null when no item has the given tag', () async {
        await dao.insertItem(health);

        expect(await dao.itemByTag(work.tag), isNull);
      });
    });

    group('itemWithColor', () {
      test('returns the item with the given color', () async {
        await dao.insertItem(health);
        final insertedWork = await dao.insertItem(work);

        expect(await dao.itemWithColor(work.colorArgb), equals(insertedWork));
      });

      test('returns null when no item has the given color', () async {
        await dao.insertItem(health);

        expect(await dao.itemWithColor(work.colorArgb), isNull);
      });
    });

    group('insertItem', () {
      test('returns the persisted row with a database-assigned id', () async {
        final inserted = await dao.insertItem(health.copyWith(id: 99));

        expect(inserted, equals(health.copyWith(id: 1)));
        expect(await dao.allItems(), equals([inserted]));
      });

      test('assigns increasing ids', () async {
        final first = await dao.insertItem(health);
        final second = await dao.insertItem(work);

        expect(first.id, equals(1));
        expect(second.id, equals(2));
      });

      test('rejects a duplicate createdTimestamp', () async {
        await dao.insertItem(health);

        await expectLater(
          dao.insertItem(
            work.copyWith(createdTimestamp: health.createdTimestamp),
          ),
          throwsA(isA<Exception>()),
        );
      });

      test('rejects a duplicate tag', () async {
        await dao.insertItem(health);

        await expectLater(
          dao.insertItem(work.copyWith(tag: health.tag)),
          throwsA(isA<Exception>()),
        );
      });

      test('rejects a duplicate color', () async {
        await dao.insertItem(health);

        await expectLater(
          dao.insertItem(work.copyWith(colorArgb: health.colorArgb)),
          throwsA(isA<Exception>()),
        );
      });

      test('rejects a duplicate descr', () async {
        await dao.insertItem(health);

        await expectLater(
          dao.insertItem(work.copyWith(descr: health.descr)),
          throwsA(isA<Exception>()),
        );
      });

      test('rejects an empty tag', () async {
        await expectLater(
          dao.insertItem(health.copyWith(tag: '')),
          throwsA(isA<Exception>()),
        );
      });

      test('rejects an empty descr', () async {
        await expectLater(
          dao.insertItem(health.copyWith(descr: '')),
          throwsA(isA<Exception>()),
        );
      });
    });

    group('updateItem', () {
      test('updates every non-key column and returns true', () async {
        final inserted = await dao.insertItem(health);
        final changed = inserted.copyWith(
          createdTimestamp: work.createdTimestamp,
          tag: work.tag,
          colorArgb: work.colorArgb,
          descr: work.descr,
        );

        expect(await dao.updateItem(changed), isTrue);
        expect(await dao.allItems(), equals([changed]));
      });

      test('returns false when no row matches the id', () async {
        final inserted = await dao.insertItem(health);

        expect(
          await dao.updateItem(work.copyWith(id: inserted.id + 1)),
          isFalse,
        );
        expect(await dao.allItems(), equals([inserted]));
      });
    });

    group('deleteItem', () {
      test('deletes the matching row and returns true', () async {
        final insertedHealth = await dao.insertItem(health);
        final insertedWork = await dao.insertItem(work);

        expect(await dao.deleteItem(insertedHealth), isTrue);
        expect(await dao.allItems(), equals([insertedWork]));
      });

      test('returns false when no row matches the id', () async {
        final inserted = await dao.insertItem(health);

        expect(
          await dao.deleteItem(inserted.copyWith(id: inserted.id + 1)),
          isFalse,
        );
        expect(await dao.allItems(), equals([inserted]));
      });
    });
  });
}
