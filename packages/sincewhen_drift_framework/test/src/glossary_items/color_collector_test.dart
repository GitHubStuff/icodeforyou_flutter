// packages/sincewhen_drift_framework/test/src/glossary_items/color_collector_test.dart

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sincewhen_drift_framework/src/database/database.dart';
import 'package:sincewhen_drift_framework/src/glossary_items/color_collector.dart';
import 'package:sincewhen_models/sincewhen_models.dart';

void main() {
  group('ColorCollector', () {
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
    late ColorCollector collector;

    setUp(() {
      database = SinceWhenDatabase(NativeDatabase.memory());
      collector = ColorCollector(dao: database.glossaryItemsDao);
    });

    tearDown(() => database.close());

    test('exposes the dao it was created with', () {
      expect(collector.dao, same(database.glossaryItemsDao));
    });

    group('getList', () {
      test('returns an empty list when count is zero', () async {
        expect(await collector.getList(count: 0), isEmpty);
      });

      test('returns exactly count colors', () async {
        expect(await collector.getList(count: 8), hasLength(8));
      });

      test('returns distinct colors', () async {
        final colors = await collector.getList(count: 8);

        expect(colors.toSet(), hasLength(colors.length));
      });

      test('returns no color used by an existing glossary item', () async {
        await database.glossaryItemsDao.insertItem(health);
        await database.glossaryItemsDao.insertItem(work);

        final colors = await collector.getList(count: 8);

        expect(colors, hasLength(8));
        expect(colors, isNot(contains(health.colorArgb)));
        expect(colors, isNot(contains(work.colorArgb)));
      });

      test('returns colors that can all be inserted', () async {
        final colors = await collector.getList(count: 3);

        for (final (index, color) in colors.indexed) {
          await database.glossaryItemsDao.insertItem(
            GlossaryItem(
              id: 0,
              createdTimestamp: index,
              tag: 'Tag $index',
              colorArgb: color,
              descr: 'Description $index',
            ),
          );
        }

        expect(
          await database.glossaryItemsDao.allColorArgbValues(),
          equals(colors.toSet()),
        );
      });
    });
  });
}
