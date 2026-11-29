// packages/sincewhen_drift_framework/test/src/tables/sincewhen_items/sincewhen_items_dao_test.dart

import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sincewhen_drift_framework/src/database/database.dart';
import 'package:sincewhen_drift_framework/src/tables/sincewhen_items/sincewhen_items_dao.dart';
import 'package:sincewhen_models/sincewhen_models.dart';

void main() {
  group('SinceWhenItemsDao', () {
    // The `id` passed to an insert is ignored: the database assigns it.
    // `minimal` leaves every nullable column null; `full` sets them all.
    const minimal = SinceWhenItem(
      id: 0,
      createdTimestamp: 1672531200000001,
      reviewedTimestamp: 1672531200000011,
      editedTimestamp: 1672531200000021,
      sequenceNumber: 0,
      content: 'Minimal content',
    );
    const full = SinceWhenItem(
      id: 0,
      createdTimestamp: 1672531200000002,
      reviewedTimestamp: 1672531200000012,
      editedTimestamp: 1672531200000022,
      sequenceNumber: 3,
      content: 'Full content',
      parentTimestamp: 1672531200000001,
      eventTimestamp: 1672531200000032,
      metaData: '{"key":"value"}',
      tldr: 'Full summary',
    );

    late SinceWhenDatabase database;
    late SinceWhenItemsDao dao;

    setUp(() {
      database = SinceWhenDatabase(NativeDatabase.memory());
      dao = database.sinceWhenItemsDao;
    });

    tearDown(() => database.close());

    group('allItems', () {
      test('returns an empty list when the table is empty', () async {
        expect(await dao.allItems(), isEmpty);
      });

      test('returns every item ordered by createdTimestamp', () async {
        final insertedFull = await dao.insertItem(full);
        final insertedMinimal = await dao.insertItem(minimal);

        expect(await dao.allItems(), equals([insertedMinimal, insertedFull]));
      });
    });

    group('watchAllItems', () {
      test('emits the current items and re-emits on change', () async {
        final emissions = StreamIterator(dao.watchAllItems());

        expect(await emissions.moveNext(), isTrue);
        expect(emissions.current, isEmpty);

        final inserted = await dao.insertItem(minimal);

        expect(await emissions.moveNext(), isTrue);
        expect(emissions.current, equals([inserted]));

        await emissions.cancel();
      });
    });

    group('itemByCreatedTimestamp', () {
      test('returns the item with the given createdTimestamp', () async {
        await dao.insertItem(minimal);
        final insertedFull = await dao.insertItem(full);

        expect(
          await dao.itemByCreatedTimestamp(full.createdTimestamp),
          equals(insertedFull),
        );
      });

      test(
        'returns null when no item has the given createdTimestamp',
        () async {
          await dao.insertItem(minimal);

          expect(
            await dao.itemByCreatedTimestamp(full.createdTimestamp),
            isNull,
          );
        },
      );
    });

    group('itemCount', () {
      test('returns zero when the table is empty', () async {
        expect(await dao.itemCount(), equals(0));
      });

      test('returns the number of items', () async {
        await dao.insertItem(minimal);
        await dao.insertItem(full);

        expect(await dao.itemCount(), equals(2));
      });
    });

    group('watchItemCount', () {
      test('emits the current count and re-emits on change', () async {
        final emissions = StreamIterator(dao.watchItemCount());

        expect(await emissions.moveNext(), isTrue);
        expect(emissions.current, equals(0));

        await dao.insertItem(minimal);

        expect(await emissions.moveNext(), isTrue);
        expect(emissions.current, equals(1));

        await emissions.cancel();
      });
    });

    group('insertItem', () {
      test('returns the persisted row with a database-assigned id', () async {
        final inserted = await dao.insertItem(full.copyWith(id: 99));

        expect(inserted, equals(full.copyWith(id: 1)));
        expect(await dao.allItems(), equals([inserted]));
      });

      test('assigns increasing ids', () async {
        final first = await dao.insertItem(minimal);
        final second = await dao.insertItem(full);

        expect(first.id, equals(1));
        expect(second.id, equals(2));
      });

      test('persists null for every unset nullable column', () async {
        final inserted = await dao.insertItem(minimal);

        expect(inserted, equals(minimal.copyWith(id: 1)));
        expect(inserted.parentTimestamp, isNull);
        expect(inserted.eventTimestamp, isNull);
        expect(inserted.metaData, isNull);
        expect(inserted.tldr, isNull);
      });

      test('rejects a duplicate createdTimestamp', () async {
        await dao.insertItem(minimal);

        await expectLater(
          dao.insertItem(
            full.copyWith(createdTimestamp: minimal.createdTimestamp),
          ),
          throwsA(isA<Exception>()),
        );
      });
    });

    group('updateItem', () {
      test('updates every non-key column and returns true', () async {
        final inserted = await dao.insertItem(minimal);
        final changed = full.copyWith(id: inserted.id);

        expect(await dao.updateItem(changed), isTrue);
        expect(await dao.allItems(), equals([changed]));
      });

      test('clears nullable columns set to null', () async {
        final inserted = await dao.insertItem(full);
        final cleared = inserted.copyWith(
          parentTimestamp: null,
          eventTimestamp: null,
          metaData: null,
          tldr: null,
        );

        expect(await dao.updateItem(cleared), isTrue);
        expect(await dao.allItems(), equals([cleared]));
      });

      test('returns false when no row matches the id', () async {
        final inserted = await dao.insertItem(minimal);

        expect(
          await dao.updateItem(full.copyWith(id: inserted.id + 1)),
          isFalse,
        );
        expect(await dao.allItems(), equals([inserted]));
      });
    });

    group('deleteItem', () {
      test('deletes the matching row and returns true', () async {
        final insertedMinimal = await dao.insertItem(minimal);
        final insertedFull = await dao.insertItem(full);

        expect(await dao.deleteItem(insertedMinimal), isTrue);
        expect(await dao.allItems(), equals([insertedFull]));
      });

      test('returns false when no row matches the id', () async {
        final inserted = await dao.insertItem(minimal);

        expect(
          await dao.deleteItem(inserted.copyWith(id: inserted.id + 1)),
          isFalse,
        );
        expect(await dao.allItems(), equals([inserted]));
      });
    });
  });
}
