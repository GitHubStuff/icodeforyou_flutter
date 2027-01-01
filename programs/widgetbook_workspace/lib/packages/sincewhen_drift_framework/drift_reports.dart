// programs/widgetbook_workspace/lib/packages/sincewhen_drift_framework/drift_reports.dart

/// What a report found, by what it looked at.
typedef DriftFacts = Map<String, Object?>;

/// Tries out the classes of `sincewhen_drift_framework`, each time on a new
/// database in memory.
///
/// Keeps Drift out of the use cases, because a file that imports Drift's
/// native database does not compile for the web.
abstract interface class DriftReports {
  /// Inserts, updates and deletes a record.
  Future<DriftFacts> sinceWhenRepository();

  /// Tags a record, then deletes the record with its tag.
  Future<DriftFacts> tagRepository();

  /// Describes the glossary table and its columns.
  Future<DriftFacts> glossaryTable();

  /// Reads and writes the glossary without a repository.
  Future<DriftFacts> glossaryDao();

  /// Collects colors that the glossary does not use yet.
  Future<DriftFacts> colorCollector();

  /// Registers everything in a service locator of its own.
  Future<DriftFacts> startup();

  /// Describes the configurations that the startup accepts.
  Future<DriftFacts> configurations();

  /// Describes the database itself.
  Future<DriftFacts> database();
}
