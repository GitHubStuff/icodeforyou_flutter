// programs/widgetbook_workspace/lib/packages/sincewhen_drift_framework/glossary_session_native.dart

import 'package:sincewhen_drift_framework/sincewhen_drift_framework.dart'
    show
        ColorCollector,
        DriftGlossaryRepository,
        SinceWhenDatabase,
        SinceWhenDatabaseOpening;
import 'package:sincewhen_models/sincewhen_models.dart' show GlossaryRepository;
import 'package:widgetbook_workspace/packages/sincewhen_drift_framework/glossary_session.dart'
    show GlossarySession;

/// Opens a glossary in an in-memory [SinceWhenDatabase].
GlossarySession? openGlossarySession() =>
    _DriftGlossarySession(SinceWhenDatabaseOpening.inMemory());

final class _DriftGlossarySession implements GlossarySession {
  new(this._database);

  final SinceWhenDatabase _database;

  @override
  late final GlossaryRepository repository = DriftGlossaryRepository(
    _database.glossaryItemsDao,
  );

  @override
  Future<int> unusedColor() async {
    final collector = ColorCollector(dao: _database.glossaryItemsDao);
    final colors = await collector.getList(count: 1);
    return colors.single;
  }

  @override
  Future<void> close() => _database.close();
}
