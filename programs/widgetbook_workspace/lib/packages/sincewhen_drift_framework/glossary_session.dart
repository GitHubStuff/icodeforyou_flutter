// programs/widgetbook_workspace/lib/packages/sincewhen_drift_framework/glossary_session.dart

import 'package:sincewhen_models/sincewhen_models.dart' show GlossaryRepository;

/// An open glossary and the means to pick colors for it.
///
/// Keeps Drift out of the use case, because a file that imports Drift's
/// native database does not compile for the web.
abstract interface class GlossarySession {
  /// The glossary's contents.
  GlossaryRepository get repository;

  /// Returns an ARGB color that no entry uses yet.
  Future<int> unusedColor();

  /// Closes the database. Nothing else may be called afterwards.
  Future<void> close();
}
