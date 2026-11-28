// packages/sincewhen_drift_framework/test/src/repositories/drift_glossary_repository_test.dart

import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sincewhen_drift_framework/src/database/database.dart';
import 'package:sincewhen_drift_framework/src/repositories/drift_glossary_repository.dart';
import 'package:sincewhen_models/sincewhen_models.dart';

void main() {
  group('DriftGlossaryRepository', () {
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
    // Typed as the contract: consumers only ever see `GlossaryRepository`.
    late GlossaryRepository repository;

    setUp(() {
      database = SinceWhenDatabase(NativeDatabase.memory());
      repository = DriftGlossaryRepository(database.glossaryItemsDao);
    });

    tearDown(() => database.close());

    test('allItems returns every item ordered by tag', () async {
      final insertedWork = await repository.insertItem(work);
      final insertedHealth = await repository.insertItem(health);

      expect(
        await repository.allItems(),
        equals([insertedHealth, insertedWork]),
      );
    });

    test('watchAllItems emits the items and re-emits on change', () async {
      final emissions = StreamIterator(repository.watchAllItems());

      expect(await emissions.moveNext(), isTrue);
      expect(emissions.current, isEmpty);

      final inserted = await repository.insertItem(health);

      expect(await emissions.moveNext(), isTrue);
      expect(emissions.current, equals([inserted]));

      await emissions.cancel();
    });

    test('allColorArgbValues returns the color of every item', () async {
      await repository.insertItem(health);
      await repository.insertItem(work);

      expect(
        await repository.allColorArgbValues(),
        equals({health.colorArgb, work.colorArgb}),
      );
    });

    test('itemByTag returns the matching item or null', () async {
      final inserted = await repository.insertItem(health);

      expect(await repository.itemByTag(health.tag), equals(inserted));
      expect(await repository.itemByTag(work.tag), isNull);
    });

    test('itemWithColor returns the matching item or null', () async {
      final inserted = await repository.insertItem(health);

      expect(
        await repository.itemWithColor(health.colorArgb),
        equals(inserted),
      );
      expect(await repository.itemWithColor(work.colorArgb), isNull);
    });

    test('itemCount returns the number of items', () async {
      expect(await repository.itemCount(), equals(0));

      await repository.insertItem(health);
      await repository.insertItem(work);

      expect(await repository.itemCount(), equals(2));
    });

    test('watchItemCount emits the count and re-emits on change', () async {
      final emissions = StreamIterator(repository.watchItemCount());

      expect(await emissions.moveNext(), isTrue);
      expect(emissions.current, equals(0));

      await repository.insertItem(health);

      expect(await emissions.moveNext(), isTrue);
      expect(emissions.current, equals(1));

      await emissions.cancel();
    });

    test('insertItem returns the persisted row with its id', () async {
      final inserted = await repository.insertItem(health);

      expect(inserted, equals(health.copyWith(id: 1)));
      expect(await repository.allItems(), equals([inserted]));
    });

    test('updateItem updates the matching row', () async {
      final inserted = await repository.insertItem(health);
      final changed = work.copyWith(id: inserted.id);

      expect(await repository.updateItem(changed), isTrue);
      expect(await repository.allItems(), equals([changed]));
      expect(
        await repository.updateItem(changed.copyWith(id: inserted.id + 1)),
        isFalse,
      );
    });

    test('deleteItem deletes the matching row', () async {
      final inserted = await repository.insertItem(health);

      expect(
        await repository.deleteItem(inserted.copyWith(id: inserted.id + 1)),
        isFalse,
      );
      expect(await repository.deleteItem(inserted), isTrue);
      expect(await repository.allItems(), isEmpty);
    });
  });
}
