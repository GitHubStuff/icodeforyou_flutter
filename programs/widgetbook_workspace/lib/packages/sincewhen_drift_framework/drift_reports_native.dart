// programs/widgetbook_workspace/lib/packages/sincewhen_drift_framework/drift_reports_native.dart

import 'package:get_it/get_it.dart' show GetIt;
import 'package:sincewhen_drift_framework/sincewhen_drift_framework.dart'
    show
        ColorCollector,
        DriftSinceWhenRepository,
        DriftTagRepository,
        GlossaryItems,
        GlossaryItemsDao,
        GlossaryItemsDaoAbstract,
        SinceWhenAppFolderConfiguration,
        SinceWhenConfiguration,
        SinceWhenDatabase,
        SinceWhenDatabaseOpening,
        SinceWhenDocumentsConfiguration,
        SinceWhenInMemoryConfiguration,
        SinceWhenStartup;
import 'package:sincewhen_models/sincewhen_models.dart'
    show
        GlossaryItem,
        GlossaryRepository,
        SinceWhenItem,
        SinceWhenRepository,
        TagItem,
        TagRepository;
import 'package:widgetbook_workspace/packages/sincewhen_drift_framework/drift_reports.dart'
    show DriftFacts, DriftReports;

/// Creates reports that run on native databases in memory.
DriftReports? createDriftReports() => const _NativeDriftReports();

const GlossaryItem _entry = GlossaryItem(
  id: 0,
  createdTimestamp: 1,
  tag: 'Home',
  colorArgb: 0xFF2196F3,
  descr: 'Around the house',
);

const SinceWhenItem _record = SinceWhenItem(
  id: 0,
  createdTimestamp: 1,
  reviewedTimestamp: 1,
  editedTimestamp: 1,
  sequenceNumber: 0,
  content: 'Replaced the tap washer',
);

final class _NativeDriftReports implements DriftReports {
  const new();

  @override
  Future<DriftFacts> sinceWhenRepository() => _withDatabase((database) async {
    final SinceWhenRepository repository = DriftSinceWhenRepository(
      database.sinceWhenItemsDao,
    );
    final inserted = await repository.insertItem(_record);
    final isUpdated = await repository.updateItem(
      inserted.copyWith(content: 'Replaced the tap'),
    );
    final found = await repository.itemByCreatedTimestamp(
      inserted.createdTimestamp,
    );
    final isDeleted = await repository.deleteItem(inserted);

    return {
      'insertItem': 'id ${inserted.id}',
      'updateItem': isUpdated,
      'itemByCreatedTimestamp': found?.content,
      'deleteItem': isDeleted,
      'itemCount': await repository.itemCount(),
    };
  });

  @override
  Future<DriftFacts> tagRepository() => _withDatabase((database) async {
    final TagRepository repository = DriftTagRepository(database.tagItemsDao);
    final entry = await database.glossaryItemsDao.insertItem(_entry);
    final record = await database.sinceWhenItemsDao.insertItem(_record);
    final tag = await repository.insertItem(
      TagItem(
        id: 0,
        recordTimestamp: record.createdTimestamp,
        glossaryTimestamp: entry.createdTimestamp,
      ),
    );
    final ofRecord = await repository.itemsForRecord(record.createdTimestamp);
    final ofEntry = await repository.itemsForGlossary(entry.createdTimestamp);
    await database.sinceWhenItemsDao.deleteItem(record);

    return {
      'insertItem': 'id ${tag.id}',
      'itemsForRecord': ofRecord.length,
      'itemsForGlossary': ofEntry.length,
      'itemCount once the record is deleted': await repository.itemCount(),
    };
  });

  @override
  Future<DriftFacts> glossaryTable() => _withDatabase((database) async {
    final GlossaryItems table = database.glossaryItems;

    return {
      'tableName': table.tableName,
      for (final column in database.glossaryItems.$columns)
        column.name: column.type,
    };
  });

  @override
  Future<DriftFacts> glossaryDao() => _withDatabase((database) async {
    final GlossaryItemsDao dao = database.glossaryItemsDao;
    final inserted = await dao.insertItem(_entry);
    final found = await dao.itemByTag(_entry.tag);
    // The interface holds the one call that ColorCollector's users need.
    final GlossaryItemsDaoAbstract colors = dao;

    return {
      'insertItem': 'id ${inserted.id}',
      'itemByTag': found?.descr,
      'itemCount': await dao.itemCount(),
      'allColorArgbValues': await colors.allColorArgbValues(),
    };
  });

  @override
  Future<DriftFacts> colorCollector() => _withDatabase((database) async {
    final collector = ColorCollector(dao: database.glossaryItemsDao);
    final colors = await collector.getList(count: 5);

    return {
      for (final (index, color) in colors.indexed)
        'color ${index + 1}': '0x${color.toRadixString(16).toUpperCase()}',
    };
  });

  @override
  Future<DriftFacts> startup() async {
    final getIt = GetIt.asNewInstance();
    await SinceWhenStartup.start(getIt, const SinceWhenInMemoryConfiguration());
    try {
      final glossary = getIt<GlossaryRepository>();
      await glossary.insertItem(_entry);

      return {
        'SinceWhenDatabase': getIt.isRegistered<SinceWhenDatabase>(),
        'SinceWhenRepository': getIt.isRegistered<SinceWhenRepository>(),
        'TagRepository': getIt.isRegistered<TagRepository>(),
        'GlossaryRepository': getIt.isRegistered<GlossaryRepository>(),
        'entries after one insert': await glossary.itemCount(),
      };
    } finally {
      await getIt<SinceWhenDatabase>().close();
      await getIt.reset();
    }
  }

  @override
  Future<DriftFacts> configurations() async {
    const fileName = 'sincewhen.sqlite';
    const configurations = <SinceWhenConfiguration>[
      SinceWhenInMemoryConfiguration(),
      SinceWhenDocumentsConfiguration(fileName: fileName),
      SinceWhenAppFolderConfiguration(fileName: fileName),
    ];

    return {
      for (final configuration in configurations)
        '${configuration.runtimeType}': switch (configuration) {
          SinceWhenInMemoryConfiguration() => 'gone when the app closes',
          SinceWhenDocumentsConfiguration(:final fileName) =>
            '$fileName in the documents folder',
          SinceWhenAppFolderConfiguration(:final fileName) =>
            '$fileName in the app support folder',
        },
    };
  }

  @override
  Future<DriftFacts> database() => _withDatabase((database) async {
    return {
      'opened with': 'SinceWhenDatabaseOpening.inMemory',
      'schemaVersion': database.schemaVersion,
      'tables': [for (final table in database.allTables) table.actualTableName]
          .join(', '),
    };
  });

  /// Runs [report] on a new database, and closes it whatever happens.
  Future<DriftFacts> _withDatabase(
    Future<DriftFacts> Function(SinceWhenDatabase database) report,
  ) async {
    final database = SinceWhenDatabaseOpening.inMemory();
    try {
      return await report(database);
    } finally {
      await database.close();
    }
  }
}
