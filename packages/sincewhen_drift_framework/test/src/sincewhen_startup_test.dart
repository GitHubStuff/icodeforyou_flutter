// packages/sincewhen_drift_framework/test/src/sincewhen_startup_test.dart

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
import 'package:sincewhen_drift_framework/src/sincewhen_startup.dart';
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
  late PathProviderPlatform originalPlatform;
  late Directory root;
  late Directory supportFolder;
  late Directory documentsFolder;
  late GetIt getIt;

  // Assigned at runtime on purpose: a compile-time constant argument
  // would make the configuration constructors constant expressions,
  // which never execute and so can never be measured by coverage.
  late String fileName;

  setUp(() {
    root = Directory.systemTemp.createTempSync('sincewhen_drift_framework_');
    supportFolder = Directory(p.join(root.path, 'support'))..createSync();
    documentsFolder = Directory(p.join(root.path, 'documents'))..createSync();
    fileName = '${p.basename(root.path)}.sqlite';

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

  /// Expects the database, every DAO, and every repository contract to
  /// be registered on [getIt] and bound to the drift implementations.
  void expectSubsystemRegistered() {
    expect(getIt.isRegistered<SinceWhenDatabase>(), isTrue);

    expect(getIt.isRegistered<GlossaryItemsDao>(), isTrue);
    expect(getIt.isRegistered<SinceWhenItemsDao>(), isTrue);
    expect(getIt.isRegistered<TagItemsDao>(), isTrue);

    expect(getIt<GlossaryRepository>(), isA<DriftGlossaryRepository>());
    expect(getIt<SinceWhenRepository>(), isA<DriftSinceWhenRepository>());
    expect(getIt<TagRepository>(), isA<DriftTagRepository>());
  }

  group('SinceWhenDocumentsConfiguration', () {
    test('holds the file name', () {
      final configuration = SinceWhenDocumentsConfiguration(
        fileName: fileName,
      );

      expect(configuration, isA<SinceWhenConfiguration>());
      expect(configuration.fileName, equals(fileName));
    });
  });

  group('SinceWhenAppFolderConfiguration', () {
    test('holds the file name', () {
      final configuration = SinceWhenAppFolderConfiguration(
        fileName: fileName,
      );

      expect(configuration, isA<SinceWhenConfiguration>());
      expect(configuration.fileName, equals(fileName));
    });
  });

  group('SinceWhenInMemoryConfiguration', () {
    test('is a configuration', () {
      // Deliberately not const, so the constructor executes at runtime
      // and is measured by coverage.
      // ignore: prefer_const_constructors
      final configuration = SinceWhenInMemoryConfiguration();

      expect(configuration, isA<SinceWhenConfiguration>());
    });
  });

  group('SinceWhenStartup', () {
    group('start', () {
      test('registers and warms the documents-folder subsystem', () async {
        await SinceWhenStartup.start(
          getIt,
          SinceWhenDocumentsConfiguration(fileName: fileName),
        );

        expectSubsystemRegistered();
        expect(
          File(p.join(documentsFolder.path, fileName)).existsSync(),
          isTrue,
        );
        expect(supportFolder.listSync(), isEmpty);
      });

      test('registers and warms the app-folder subsystem', () async {
        await SinceWhenStartup.start(
          getIt,
          SinceWhenAppFolderConfiguration(fileName: fileName),
        );

        expectSubsystemRegistered();
        expect(
          File(p.join(supportFolder.path, fileName)).existsSync(),
          isTrue,
        );
        expect(documentsFolder.listSync(), isEmpty);
      });

      test('registers and warms the in-memory subsystem', () async {
        await SinceWhenStartup.start(
          getIt,
          // ignore: prefer_const_constructors
          SinceWhenInMemoryConfiguration(),
        );

        expectSubsystemRegistered();
        expect(supportFolder.listSync(), isEmpty);
        expect(documentsFolder.listSync(), isEmpty);
      });

      test('leaves every repository usable', () async {
        await SinceWhenStartup.start(
          getIt,
          // ignore: prefer_const_constructors
          SinceWhenInMemoryConfiguration(),
        );

        expect(await getIt<GlossaryRepository>().itemCount(), equals(0));
        expect(await getIt<SinceWhenRepository>().itemCount(), equals(0));
        expect(await getIt<TagRepository>().itemCount(), equals(0));
      });

      test('wires every DAO and repository to one database', () async {
        await SinceWhenStartup.start(
          getIt,
          // ignore: prefer_const_constructors
          SinceWhenInMemoryConfiguration(),
        );

        final database = getIt<SinceWhenDatabase>();

        expect(getIt<GlossaryItemsDao>(), same(database.glossaryItemsDao));
        expect(getIt<SinceWhenItemsDao>(), same(database.sinceWhenItemsDao));
        expect(getIt<TagItemsDao>(), same(database.tagItemsDao));
      });
    });

    group('warm', () {
      test('completes once the subsystem is registered', () async {
        await SinceWhenStartup.start(
          getIt,
          // ignore: prefer_const_constructors
          SinceWhenInMemoryConfiguration(),
        );

        await expectLater(SinceWhenStartup.warm(getIt), completes);
      });

      test('fails when the subsystem is not registered', () async {
        await expectLater(
          SinceWhenStartup.warm(getIt),
          throwsA(isA<Error>()),
        );
      });
    });
  });
}
