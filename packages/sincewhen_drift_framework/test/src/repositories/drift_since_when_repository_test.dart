// packages/sincewhen_drift_framework/test/src/repositories/drift_since_when_repository_test.dart

import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sincewhen_drift_framework/src/database/database.dart';
import 'package:sincewhen_drift_framework/src/repositories/drift_since_when_repository.dart';
import 'package:sincewhen_models/sincewhen_models.dart';

void main() {
  group('DriftSinceWhenRepository', () {
    // The `id` passed to an insert is ignored: the database assigns it.
    const first = SinceWhenItem(
      id: 0,
      createdTimestamp: 1672531200000001,
      reviewedTimestamp: 1672531200000011,
      editedTimestamp: 1672531200000021,
      sequenceNumber: 0,
      content: 'First content',
    );
    const second = SinceWhenItem(
      id: 0,
      createdTimestamp: 1672531200000002,
      reviewedTimestamp: 1672531200000012,
      editedTimestamp: 1672531200000022,
      sequenceNumber: 3,
      content: 'Second content',
      parentTimestamp: 1672531200000001,
      eventTimestamp: 1672531200000032,
      metaData: '{"key":"value"}',
      tldr: 'Second summary',
    );

    late SinceWhenDatabase database;
    // Typed as the contract: consumers only ever see `SinceWhenRepository`.
    late SinceWhenRepository repository;

    setUp(() {
      database = SinceWhenDatabase(NativeDatabase.memory());
      repository = DriftSinceWhenRepository(database.sinceWhenItemsDao);
    });

    tearDown(() => database.close());

    test('allItems returns every item ordered by createdTimestamp', () async {
      final insertedSecond = await repository.insertItem(second);
      final insertedFirst = await repository.insertItem(first);

      expect(
        await repository.allItems(),
        equals([insertedFirst, insertedSecond]),
      );
    });

    test('watchAllItems emits the items and re-emits on change', () async {
      final emissions = StreamIterator(repository.watchAllItems());

      expect(await emissions.moveNext(), isTrue);
      expect(emissions.current, isEmpty);

      final inserted = await repository.insertItem(first);

      expect(await emissions.moveNext(), isTrue);
      expect(emissions.current, equals([inserted]));

      await emissions.cancel();
    });

    test('itemByCreatedTimestamp returns the matching item or null', () async {
      final inserted = await repository.insertItem(first);

      expect(
        await repository.itemByCreatedTimestamp(first.createdTimestamp),
        equals(inserted),
      );
      expect(
        await repository.itemByCreatedTimestamp(second.createdTimestamp),
        isNull,
      );
    });

    test('itemCount returns the number of items', () async {
      expect(await repository.itemCount(), equals(0));

      await repository.insertItem(first);
      await repository.insertItem(second);

      expect(await repository.itemCount(), equals(2));
    });

    test('watchItemCount emits the count and re-emits on change', () async {
      final emissions = StreamIterator(repository.watchItemCount());

      expect(await emissions.moveNext(), isTrue);
      expect(emissions.current, equals(0));

      await repository.insertItem(first);

      expect(await emissions.moveNext(), isTrue);
      expect(emissions.current, equals(1));

      await emissions.cancel();
    });

    test('insertItem returns the persisted row with its id', () async {
      final inserted = await repository.insertItem(second);

      expect(inserted, equals(second.copyWith(id: 1)));
      expect(await repository.allItems(), equals([inserted]));
    });

    test('updateItem updates the matching row', () async {
      final inserted = await repository.insertItem(first);
      final changed = second.copyWith(id: inserted.id);

      expect(await repository.updateItem(changed), isTrue);
      expect(await repository.allItems(), equals([changed]));
      expect(
        await repository.updateItem(changed.copyWith(id: inserted.id + 1)),
        isFalse,
      );
    });

    test('deleteItem deletes the matching row', () async {
      final inserted = await repository.insertItem(first);

      expect(
        await repository.deleteItem(inserted.copyWith(id: inserted.id + 1)),
        isFalse,
      );
      expect(await repository.deleteItem(inserted), isTrue);
      expect(await repository.allItems(), isEmpty);
    });
  });
}
