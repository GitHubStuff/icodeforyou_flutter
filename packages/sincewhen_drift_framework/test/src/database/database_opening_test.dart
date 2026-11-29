// packages/sincewhen_drift_framework/test/src/database/database_opening_test.dart

import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:sincewhen_drift_framework/src/database/database.dart';
import 'package:sincewhen_drift_framework/src/database/database_opening.dart';
import 'package:sincewhen_models/sincewhen_models.dart';

/// Resolves the application support and documents folders to fixed
/// paths, so no platform channel is involved.
class _FakePathProviderPlatform extends PathProviderPlatform
    with MockPlatformInterfaceMixin {
  _FakePathProviderPlatform({
    required this.supportPath,
    required this.documentsPath,
  });

  final String supportPath;
  final String documentsPath;

  @override
  Future<String?> getApplicationSupportPath() async => supportPath;

  @override
  Future<String?> getApplicationDocumentsPath() async => documentsPath;
}

void main() {
  group('SinceWhenDatabaseOpening', () {
    const fileName = 'since_when_test.sqlite';
    const health = GlossaryItem(
      id: 0,
      createdTimestamp: 1672531200000001,
      tag: 'Health',
      colorArgb: 0xFFE53935,
      descr: 'For health data',
    );

    late PathProviderPlatform originalPlatform;
    late Directory root;
    late Directory supportFolder;
    late Directory documentsFolder;
    late List<SinceWhenDatabase> opened;

    /// Registers [database] for closing in `tearDown` and returns it.
    SinceWhenDatabase track(SinceWhenDatabase database) {
      opened.add(database);
      return database;
    }

    setUp(() {
      opened = [];
      root = Directory.systemTemp.createTempSync('sincewhen_drift_framework_');
      supportFolder = Directory(p.join(root.path, 'support'))..createSync();
      documentsFolder = Directory(p.join(root.path, 'documents'))..createSync();

      originalPlatform = PathProviderPlatform.instance;
      PathProviderPlatform.instance = _FakePathProviderPlatform(
        supportPath: supportFolder.path,
        documentsPath: documentsFolder.path,
      );
    });

    tearDown(() async {
      for (final database in opened) {
        await database.close();
      }
      PathProviderPlatform.instance = originalPlatform;
      root.deleteSync(recursive: true);
    });

    group('inMemory', () {
      test('opens a usable, empty database', () async {
        final database = track(SinceWhenDatabaseOpening.inMemory());

        expect(await database.glossaryItemsDao.itemCount(), equals(0));
        expect(await database.sinceWhenItemsDao.itemCount(), equals(0));
        expect(await database.tagItemsDao.itemCount(), equals(0));
      });

      test('shares no data between instances', () async {
        // Two live instances are the point of this test and each has its
        // own executor, so drift's multiple-instances warning is noise.
        driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
        addTearDown(
          () => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false,
        );

        final first = track(SinceWhenDatabaseOpening.inMemory());
        final second = track(SinceWhenDatabaseOpening.inMemory());

        await first.glossaryItemsDao.insertItem(health);

        expect(await first.glossaryItemsDao.itemCount(), equals(1));
        expect(await second.glossaryItemsDao.itemCount(), equals(0));
      });

      test('writes nothing to the support or documents folder', () async {
        final database = track(SinceWhenDatabaseOpening.inMemory());

        await database.glossaryItemsDao.insertItem(health);

        expect(supportFolder.listSync(), isEmpty);
        expect(documentsFolder.listSync(), isEmpty);
      });
    });

    group('inAppFolder', () {
      test('creates the file in the application support folder', () async {
        final database = track(
          SinceWhenDatabaseOpening.inAppFolder(fileName: fileName),
        );

        expect(await database.glossaryItemsDao.itemCount(), equals(0));

        expect(
          File(p.join(supportFolder.path, fileName)).existsSync(),
          isTrue,
        );
        expect(documentsFolder.listSync(), isEmpty);
      });

      test('does not touch the folder until the first query', () async {
        final database = track(
          SinceWhenDatabaseOpening.inAppFolder(fileName: fileName),
        );

        expect(supportFolder.listSync(), isEmpty);

        await database.glossaryItemsDao.itemCount();

        expect(supportFolder.listSync(), isNotEmpty);
      });

      test('persists data across close and reopen', () async {
        final first = SinceWhenDatabaseOpening.inAppFolder(fileName: fileName);
        final inserted = await first.glossaryItemsDao.insertItem(health);
        await first.close();

        final second = track(
          SinceWhenDatabaseOpening.inAppFolder(fileName: fileName),
        );

        expect(await second.glossaryItemsDao.allItems(), equals([inserted]));
      });
    });

    group('inDocumentFolder', () {
      test('creates the file in the application documents folder', () async {
        final database = track(
          SinceWhenDatabaseOpening.inDocumentFolder(fileName: fileName),
        );

        expect(await database.glossaryItemsDao.itemCount(), equals(0));

        expect(
          File(p.join(documentsFolder.path, fileName)).existsSync(),
          isTrue,
        );
        expect(supportFolder.listSync(), isEmpty);
      });

      test('does not touch the folder until the first query', () async {
        final database = track(
          SinceWhenDatabaseOpening.inDocumentFolder(fileName: fileName),
        );

        expect(documentsFolder.listSync(), isEmpty);

        await database.glossaryItemsDao.itemCount();

        expect(documentsFolder.listSync(), isNotEmpty);
      });

      test('persists data across close and reopen', () async {
        final first = SinceWhenDatabaseOpening.inDocumentFolder(
          fileName: fileName,
        );
        final inserted = await first.glossaryItemsDao.insertItem(health);
        await first.close();

        final second = track(
          SinceWhenDatabaseOpening.inDocumentFolder(fileName: fileName),
        );

        expect(await second.glossaryItemsDao.allItems(), equals([inserted]));
      });
    });
  });
}
