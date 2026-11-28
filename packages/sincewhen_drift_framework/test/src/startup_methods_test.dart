// packages/sincewhen_drift_framework/test/src/startup_methods_test.dart

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:sincewhen_drift_framework/src/database/database.dart';
import 'package:sincewhen_drift_framework/src/repositories/drift_glossary_repository.dart';
import 'package:sincewhen_drift_framework/src/repositories/drift_since_when_repository.dart';
import 'package:sincewhen_drift_framework/src/repositories/drift_tag_repository.dart';
import 'package:sincewhen_drift_framework/src/startup_methods.dart';
import 'package:sincewhen_drift_framework/src/tables/glossary_items/glossary_items_dao.dart';
import 'package:sincewhen_drift_framework/src/tables/sincewhen_items/sincewhen_items_dao.dart';
import 'package:sincewhen_drift_framework/src/tables/tag_items/tag_items_dao.dart';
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
  group('startup methods', () {
    const fileName = 'since_when_test.sqlite';

    late PathProviderPlatform originalPlatform;
    late Directory root;
    late Directory supportFolder;
    late Directory documentsFolder;
    late GetIt getIt;

    setUp(() {
      root = Directory.systemTemp.createTempSync('sincewhen_drift_framework_');
      supportFolder = Directory(p.join(root.path, 'support'))..createSync();
      documentsFolder = Directory(p.join(root.path, 'documents'))..createSync();

      originalPlatform = PathProviderPlatform.instance;
      PathProviderPlatform.instance = _FakePathProviderPlatform(
        supportPath: supportFolder.path,
        documentsPath: documentsFolder.path,
      );

      getIt = GetIt.asNewInstance();
    });

    tearDown(() async {
      if (getIt.isRegistered<SinceWhenDatabase>()) {
        await getIt<SinceWhenDatabase>().close();
      }
      await getIt.reset();
      PathProviderPlatform.instance = originalPlatform;
      root.deleteSync(recursive: true);
    });

    group('registerInMemoryDatabaseLazy', () {
      test('registers the concrete database as a singleton', () {
        expect(getIt.isRegistered<SinceWhenDatabase>(), isFalse);

        registerInMemoryDatabaseLazy(getIt);

        expect(getIt.isRegistered<SinceWhenDatabase>(), isTrue);
        expect(
          getIt<SinceWhenDatabase>(),
          same(getIt<SinceWhenDatabase>()),
        );
      });

      test('registers a usable database that writes no files', () async {
        registerInMemoryDatabaseLazy(getIt);

        final database = getIt<SinceWhenDatabase>();

        expect(await database.glossaryItemsDao.itemCount(), equals(0));
        expect(supportFolder.listSync(), isEmpty);
        expect(documentsFolder.listSync(), isEmpty);
      });
    });

    group('registerAppDatabaseLazy', () {
      test('registers the concrete database as a singleton', () {
        registerAppDatabaseLazy(getIt, fileName: fileName);

        expect(getIt.isRegistered<SinceWhenDatabase>(), isTrue);
        expect(
          getIt<SinceWhenDatabase>(),
          same(getIt<SinceWhenDatabase>()),
        );
      });

      test('touches no folder on registration or resolution', () {
        registerAppDatabaseLazy(getIt, fileName: fileName);
        getIt<SinceWhenDatabase>();

        expect(supportFolder.listSync(), isEmpty);
        expect(documentsFolder.listSync(), isEmpty);
      });

      test('opens the file in the application support folder', () async {
        registerAppDatabaseLazy(getIt, fileName: fileName);

        final database = getIt<SinceWhenDatabase>();

        expect(await database.glossaryItemsDao.itemCount(), equals(0));
        expect(
          File(p.join(supportFolder.path, fileName)).existsSync(),
          isTrue,
        );
        expect(documentsFolder.listSync(), isEmpty);
      });
    });

    group('registerDocumentDatabaseLazy', () {
      test('registers the concrete database as a singleton', () {
        registerDocumentDatabaseLazy(getIt, fileName: fileName);

        expect(getIt.isRegistered<SinceWhenDatabase>(), isTrue);
        expect(
          getIt<SinceWhenDatabase>(),
          same(getIt<SinceWhenDatabase>()),
        );
      });

      test('touches no folder on registration or resolution', () {
        registerDocumentDatabaseLazy(getIt, fileName: fileName);
        getIt<SinceWhenDatabase>();

        expect(supportFolder.listSync(), isEmpty);
        expect(documentsFolder.listSync(), isEmpty);
      });

      test('opens the file in the application documents folder', () async {
        registerDocumentDatabaseLazy(getIt, fileName: fileName);

        final database = getIt<SinceWhenDatabase>();

        expect(await database.glossaryItemsDao.itemCount(), equals(0));
        expect(
          File(p.join(documentsFolder.path, fileName)).existsSync(),
          isTrue,
        );
        expect(supportFolder.listSync(), isEmpty);
      });
    });

    group('registerGlossaryItemsDao', () {
      test('registers the dao of the registered database', () {
        registerInMemoryDatabaseLazy(getIt);
        registerGlossaryItemsDao(getIt);

        expect(getIt.isRegistered<GlossaryItemsDao>(), isTrue);
        expect(
          getIt<GlossaryItemsDao>(),
          same(getIt<SinceWhenDatabase>().glossaryItemsDao),
        );
      });
    });

    group('registerSinceWhenItemsDao', () {
      test('registers the dao of the registered database', () {
        registerInMemoryDatabaseLazy(getIt);
        registerSinceWhenItemsDao(getIt);

        expect(getIt.isRegistered<SinceWhenItemsDao>(), isTrue);
        expect(
          getIt<SinceWhenItemsDao>(),
          same(getIt<SinceWhenDatabase>().sinceWhenItemsDao),
        );
      });
    });

    group('registerTagItemsDao', () {
      test('registers the dao of the registered database', () {
        registerInMemoryDatabaseLazy(getIt);
        registerTagItemsDao(getIt);

        expect(getIt.isRegistered<TagItemsDao>(), isTrue);
        expect(
          getIt<TagItemsDao>(),
          same(getIt<SinceWhenDatabase>().tagItemsDao),
        );
      });
    });

    group('registerGlossaryRepository', () {
      test('binds the contract to the drift implementation', () async {
        registerInMemoryDatabaseLazy(getIt);
        registerGlossaryItemsDao(getIt);
        registerGlossaryRepository(getIt);

        final repository = getIt<GlossaryRepository>();

        expect(repository, isA<DriftGlossaryRepository>());
        expect(repository, same(getIt<GlossaryRepository>()));
        expect(await repository.itemCount(), equals(0));
      });

      test('does not register the concrete implementation type', () {
        registerInMemoryDatabaseLazy(getIt);
        registerGlossaryItemsDao(getIt);
        registerGlossaryRepository(getIt);

        expect(getIt.isRegistered<DriftGlossaryRepository>(), isFalse);
      });
    });

    group('registerSinceWhenRepository', () {
      test('binds the contract to the drift implementation', () async {
        registerInMemoryDatabaseLazy(getIt);
        registerSinceWhenItemsDao(getIt);
        registerSinceWhenRepository(getIt);

        final repository = getIt<SinceWhenRepository>();

        expect(repository, isA<DriftSinceWhenRepository>());
        expect(repository, same(getIt<SinceWhenRepository>()));
        expect(await repository.itemCount(), equals(0));
      });

      test('does not register the concrete implementation type', () {
        registerInMemoryDatabaseLazy(getIt);
        registerSinceWhenItemsDao(getIt);
        registerSinceWhenRepository(getIt);

        expect(getIt.isRegistered<DriftSinceWhenRepository>(), isFalse);
      });
    });

    group('registerTagRepository', () {
      test('binds the contract to the drift implementation', () async {
        registerInMemoryDatabaseLazy(getIt);
        registerTagItemsDao(getIt);
        registerTagRepository(getIt);

        final repository = getIt<TagRepository>();

        expect(repository, isA<DriftTagRepository>());
        expect(repository, same(getIt<TagRepository>()));
        expect(await repository.itemCount(), equals(0));
      });

      test('does not register the concrete implementation type', () {
        registerInMemoryDatabaseLazy(getIt);
        registerTagItemsDao(getIt);
        registerTagRepository(getIt);

        expect(getIt.isRegistered<DriftTagRepository>(), isFalse);
      });
    });

    group('warmStartDatabase', () {
      test('completes for an in-memory database', () async {
        registerInMemoryDatabaseLazy(getIt);
        registerGlossaryItemsDao(getIt);

        await expectLater(warmStartDatabase(getIt), completes);
      });

      test('forces a persisted database open', () async {
        registerAppDatabaseLazy(getIt, fileName: fileName);
        registerGlossaryItemsDao(getIt);

        expect(supportFolder.listSync(), isEmpty);

        await warmStartDatabase(getIt);

        expect(
          File(p.join(supportFolder.path, fileName)).existsSync(),
          isTrue,
        );
      });
    });
  });
}
